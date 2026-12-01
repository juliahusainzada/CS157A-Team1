package studyspotter.auth;

public class User { //create new User class and store info from db
    private int userId;
    private String email;
    private String passwordHash;
    private String status;
    private String role;
    private String studentId;
    private String institution;
    private String businessName;
    private boolean verified;

    public User(int userId, String email, String passwordHash, String status, String role) {
        this(userId, email, passwordHash, status, role, null, null, null);
    }

    public User(int userId, String email, String passwordHash, String status,
                String role, String studentId, String institution,
                String businessName) {
        this.userId = userId; 
        this.email = email;
        this.passwordHash = passwordHash;
        this.status = status;
        this.role = role;
        this.studentId = studentId;
        this.institution = institution;
        this.businessName = businessName;
    }

    public int getUserId() {
        return userId;
    }
    public String getEmail() {
        return email;
    }

    public String getPasswordHash() {
    	
        return passwordHash;
    }

    public String getStatus() {
        return status;
    }

    
    public String getRole() {
        return role;
    }

    public String getStudentId() {
        return studentId;
    }

    public String getInstitution() {
        return institution;
    }

    public String getBusinessName() {
        return businessName;
    }
    public void setVerified(boolean verified) {
        this.verified = verified;
    }

    public boolean isVerified() {
        return verified;
    }

}
