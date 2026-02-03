// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title Pet Management Smart Contract
 * @dev Έξυπνο συμβόλαιο για τη διαχείριση στοιχείων κατοικίδιων
 * @author Όνομα Φοιτητή
 */
contract PetManagement {
    
    // Δομή που αποθηκεύει τα στοιχεία ενός κατοικίδιου
    struct Pet {
        string chipId;          // Μοναδικός κωδικός chip
        string name;            // Όνομα κατοικίδιου
        string species;         // Είδος κατοικίδιου (π.χ. σκύλος, γάτα)
        uint256 age;           // Ηλικία σε έτη
        address owner;          // Διεύθυνση του ιδιοκτήτη
        bool isActive;          // Κατάσταση ενεργοποίησης
        string removalReason;   // Λόγος απομάκρυνσης (αν υπάρχει)
        uint256 registrationDate; // Ημερομηνία καταχώρησης
    }
    
    // Mapping από chip ID σε Pet
    mapping(string => Pet) private pets;
    
    // Mapping από διεύθυνση χρήστη σε λίστα chip IDs των κατοικίδιών του
    mapping(address => string[]) private userPets;
    
    // Mapping για έλεγχο ύπαρξης chip ID
    mapping(string => bool) private chipExists;
    
    // Events για καταγραφή δραστηριοτήτων
    event PetRegistered(string indexed chipId, string name, address indexed owner);
    event PetNameUpdated(string indexed chipId, string oldName, string newName);
    event PetAgeIncreased(string indexed chipId, uint256 newAge);
    event PetRemoved(string indexed chipId, string reason);
    
    // Modifiers για έλεγχο δικαιωμάτων
    modifier onlyPetOwner(string memory _chipId) {
        require(chipExists[_chipId], "Pet does not exist");
        require(pets[_chipId].owner == msg.sender, "Access denied - not your pet");
        _;
    }
    
    modifier validChipId(string memory _chipId) {
        require(bytes(_chipId).length > 0, "Chip ID cannot be empty");
        _;
    }
    
    modifier petMustBeActive(string memory _chipId) {
        require(pets[_chipId].isActive, "Pet is no longer active");
        _;
    }
    
    /**
     * @dev Καταχώρηση νέου κατοικίδιου
     * @param _chipId Μοναδικός κωδικός chip
     * @param _name Όνομα κατοικίδιου
     * @param _species Είδος κατοικίδιου
     * @param _age Ηλικία κατοικίδιου
     */
    function registerPet(
        string memory _chipId,
        string memory _name,
        string memory _species,
        uint256 _age
    ) public validChipId(_chipId) {
        // Έλεγχος ότι το chip ID δεν υπάρχει ήδη
        require(!chipExists[_chipId], "Chip ID already exists");
        require(bytes(_name).length > 0, "Name cannot be empty");
        require(bytes(_species).length > 0, "Species cannot be empty");
        
        // Δημιουργία νέου κατοικίδιου
        pets[_chipId] = Pet({
            chipId: _chipId,
            name: _name,
            species: _species,
            age: _age,
            owner: msg.sender,
            isActive: true,
            removalReason: "",
            registrationDate: block.timestamp
        });
        
        // Προσθήκη του chip ID στη λίστα του χρήστη
        userPets[msg.sender].push(_chipId);
        chipExists[_chipId] = true;
        
        emit PetRegistered(_chipId, _name, msg.sender);
    }
    
    /**
     * @dev Ενημέρωση ονόματος κατοικίδιου
     * @param _chipId Κωδικός chip του κατοικίδιου
     * @param _newName Νέο όνομα
     */
    function updatePetName(string memory _chipId, string memory _newName) 
        public 
        onlyPetOwner(_chipId) 
        petMustBeActive(_chipId) 
    {
        require(bytes(_newName).length > 0, "New name cannot be empty");
        
        string memory oldName = pets[_chipId].name;
        pets[_chipId].name = _newName;
        
        emit PetNameUpdated(_chipId, oldName, _newName);
    }
    
    /**
     * @dev Αύξηση ηλικίας κατοικίδιου
     * @param _chipId Κωδικός chip του κατοικίδιου
     * @param _yearsToAdd Χρόνια που θα προστεθούν
     */
    function increasePetAge(string memory _chipId, uint256 _yearsToAdd) 
        public 
        onlyPetOwner(_chipId) 
        petMustBeActive(_chipId) 
    {
        require(_yearsToAdd > 0, "Years to add must be greater than 0");
        
        pets[_chipId].age += _yearsToAdd;
        
        emit PetAgeIncreased(_chipId, pets[_chipId].age);
    }
    
    /**
     * @dev Δήλωση απομάκρυνσης κατοικίδιου
     * @param _chipId Κωδικός chip του κατοικίδιου
     * @param _reason Λόγος απομάκρυνσης
     */
    function removePet(string memory _chipId, string memory _reason) 
        public 
        onlyPetOwner(_chipId) 
        petMustBeActive(_chipId) 
    {
        require(bytes(_reason).length > 0, "Removal reason cannot be empty");
        
        pets[_chipId].isActive = false;
        pets[_chipId].removalReason = _reason;
        
        emit PetRemoved(_chipId, _reason);
    }
    
    /**
     * @dev Ανάκτηση στοιχείων κατοικίδιου
     * @param _chipId Κωδικός chip του κατοικίδιου
     * @return chipId Κωδικός chip
     * @return name Όνομα κατοικίδιου
     * @return species Είδος κατοικίδιου
     * @return age Ηλικία κατοικίδιου
     * @return owner Διεύθυνση ιδιοκτήτη
     * @return isActive Κατάσταση ενεργοποίησης
     * @return removalReason Λόγος απομάκρυνσης
     * @return registrationDate Ημερομηνία καταχώρησης
     */
    function getPetInfo(string memory _chipId) 
        public 
        view 
        validChipId(_chipId)
        returns (
            string memory chipId,
            string memory name,
            string memory species,
            uint256 age,
            address owner,
            bool isActive,
            string memory removalReason,
            uint256 registrationDate
        ) 
    {
        require(chipExists[_chipId], "Pet does not exist");
        
        Pet memory pet = pets[_chipId];
        
        return (
            pet.chipId,
            pet.name,
            pet.species,
            pet.age,
            pet.owner,
            pet.isActive,
            pet.removalReason,
            pet.registrationDate
        );
    }
    
    /**
     * @dev Ανάκτηση λίστας των chip IDs των κατοικίδιων ενός χρήστη
     * @param _owner Διεύθυνση του ιδιοκτήτη
     * @return chipIds Πίνακας με τα chip IDs
     */
    function getUserPets(address _owner) public view returns (string[] memory) {
        return userPets[_owner];
    }
    
    /**
     * @dev Ανάκτηση των chip IDs των κατοικίδιων του χρήστη που καλεί τη συνάρτηση
     * @return chipIds Πίνακας με τα chip IDs
     */
    function getMyPets() public view returns (string[] memory) {
        return userPets[msg.sender];
    }
    
    /**
     * @dev Έλεγχος αν ένα chip ID υπάρχει
     * @param _chipId Κωδικός chip προς έλεγχο
     * @return exists true αν υπάρχει, false αλλιώς
     */
    function chipIdExists(string memory _chipId) public view returns (bool) {
        return chipExists[_chipId];
    }
    
    /**
     * @dev Ανάκτηση συνολικού αριθμού κατοικίδιων ενός χρήστη
     * @param _owner Διεύθυνση του ιδιοκτήτη
     * @return count Αριθμός κατοικίδιων
     */
    function getPetCount(address _owner) public view returns (uint256) {
        return userPets[_owner].length;
    }
}