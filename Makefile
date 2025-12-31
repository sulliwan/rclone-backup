SERVICE_NAME = rclone-backup.service
TIMER_NAME = rclone-backup.timer
INSTALL_DIR = $(HOME)/.config/systemd/user
CREDS_DIR = $(HOME)/.config/credstore.encrypted/
BACKBLAZE_API_KEY_FILE = $(CREDS_DIR)/backblaze_api_key.cred
RCLONE_ENC_PW_FILE = $(CREDS_DIR)/rclone_encryption_password.cred

.PHONY: all install uninstall setup-creds verify-installed

all: install

# 1. Setup Credentials first
$(BACKBLAZE_API_KEY_FILE):
	@mkdir -p $(CREDS_DIR)
	@echo "--- Secret Configuration ---"
	@read -s -p "Enter your B2 API KEY: " api_key_value; \
	echo ""; \
	echo -n "$$api_key_value" | systemd-creds encrypt --user --name=backblaze_api_key - $(BACKBLAZE_API_KEY_FILE)
	@echo "Secret encrypted and saved to $(CREDS_DIR)."

$(RCLONE_ENC_PW_FILE):
	@mkdir -p $(CREDS_DIR)
	@echo "--- Secret Configuration ---"
	@read -s -p "Enter your Rclone encryption password: " enc_pw_value; \
	echo ""; \
	echo -n "$$enc_pw_value" | rclone obscure - | systemd-creds encrypt --user --name=rclone_encryption_password - $(RCLONE_ENC_PW_FILE)
	@echo "Secret encrypted and saved to $(CREDS_DIR)."

# 2. The main install flow
install: $(BACKBLAZE_API_KEY_FILE) $(RCLONE_ENC_PW_FILE)
	@mkdir -p $(INSTALL_DIR)
	
	@cp $(SERVICE_NAME) $(INSTALL_DIR)/
	@cp $(TIMER_NAME) $(INSTALL_DIR)/

	@echo "Verifying the modified timer file..."
	@systemd-analyze verify $(INSTALL_DIR)/$(SERVICE_NAME) $(INSTALL_DIR)/$(TIMER_NAME) || \
		(echo "Error: Invalid timer interval provided. Cleaning up..." && rm $(INSTALL_DIR)/$(TIMER_NAME) && exit 1)

	@echo "Reloading and enabling..."
	systemctl --user daemon-reload
	systemctl --user enable --now $(TIMER_NAME)
	@echo "Installation successful."

uninstall:
	systemctl --user disable --now $(TIMER_NAME) || true
	rm -f $(INSTALL_DIR)/$(SERVICE_NAME)
	rm -f $(INSTALL_DIR)/$(TIMER_NAME)
	rm -f $(BACKBLAZE_API_KEY_FILE)
	rm -f $(RCLONE_ENC_PW_FILE)
	@echo "Uninstallation complete."
	systemctl --user daemon-reload