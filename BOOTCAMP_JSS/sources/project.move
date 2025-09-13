 module MyModule::ClubManagement {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    use std::vector;

    /// Error codes
    const E_CLUB_NOT_EXISTS: u64 = 1;
    const E_ALREADY_MEMBER: u64 = 2;
    const E_INSUFFICIENT_PAYMENT: u64 = 3;

    /// Struct representing a blockchain-based club
    struct Club has store, key {
        owner: address,
        membership_fee: u64,
        members: vector<address>,
        total_funds: u64,
    }

    /// Function to create a new club with membership fee
    public fun create_club(
        creator: &signer, 
        fee: u64
    ) {
        let creator_addr = signer::address_of(creator);
        
        let club = Club {
            owner: creator_addr,
            membership_fee: fee,
            members: vector::empty<address>(),
            total_funds: 0,
        };
        
        // Add creator as first member
        vector::push_back(&mut club.members, creator_addr);
        
        move_to(creator, club);
    }

    /// Function to join club by paying membership fee
    public fun join_club(
        new_member: &signer,
        club_owner: address,
        payment: u64
    ) acquires Club {
        // Verify club exists
        assert!(exists<Club>(club_owner), E_CLUB_NOT_EXISTS);
        
        let club = borrow_global_mut<Club>(club_owner);
        let member_addr = signer::address_of(new_member);
        
        // Check if already a member
        assert!(!vector::contains(&club.members, &member_addr), E_ALREADY_MEMBER);
        
        // Verify payment is sufficient
        assert!(payment >= club.membership_fee, E_INSUFFICIENT_PAYMENT);
        
        // Transfer membership fee to club owner
        let fee_payment = coin::withdraw<AptosCoin>(new_member, payment);
        coin::deposit<AptosCoin>(club_owner, fee_payment);
        
        // Add new member and update funds
        vector::push_back(&mut club.members, member_addr);
        club.total_funds = club.total_funds + payment;
    }
}