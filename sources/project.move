module MyModule::BlockchainLogin {
    use aptos_framework::signer;
    use aptos_framework::timestamp;
    use std::string::String;

    /// Struct representing a user's login session
    struct LoginSession has store, key {
        username: String,           // User's chosen username
        login_time: u64,           // Timestamp of last login
        is_active: bool,           // Whether session is currently active
        login_count: u64,          // Total number of logins
    }

    /// Error codes
    const E_SESSION_NOT_FOUND: u64 = 1;
    const E_SESSION_ALREADY_EXISTS: u64 = 2;

    /// Function to register/login a user with their wallet
    /// Creates a new session or updates existing one
    public fun login_with_wallet(
        user: &signer, 
        username: String
    ) acquires LoginSession {
        let user_addr = signer::address_of(user);
        let current_time = timestamp::now_microseconds();

        // Check if user already has a session
        if (exists<LoginSession>(user_addr)) {
            // Update existing session
            let session = borrow_global_mut<LoginSession>(user_addr);
            session.login_time = current_time;
            session.is_active = true;
            session.login_count = session.login_count + 1;
        } else {
            // Create new session for first-time user
            let new_session = LoginSession {
                username,
                login_time: current_time,
                is_active: true,
                login_count: 1,
            };
            move_to(user, new_session);
        }
    }

    /// Function to logout and deactivate the user's session
    public fun logout(user: &signer) acquires LoginSession {
        let user_addr = signer::address_of(user);
        assert!(exists<LoginSession>(user_addr), E_SESSION_NOT_FOUND);
        
        let session = borrow_global_mut<LoginSession>(user_addr);
        session.is_active = false;
    }

    /// View function to check if a user is currently logged in
    #[view]
    public fun is_user_logged_in(user_addr: address): bool acquires LoginSession {
        if (exists<LoginSession>(user_addr)) {
            let session = borrow_global<LoginSession>(user_addr);
            session.is_active
        } else {
            false
        }
    }
}