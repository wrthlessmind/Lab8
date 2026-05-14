package org.example.model;

import java.util.ArrayList;
import java.util.List;

public class Person {
    private String fullName;
    private String phone;
    private String email;
    private List<LabWork> labWorks = new ArrayList<>();

    public Person() {}

    public Person(String fullName, String phone, String email) {
        this.fullName = fullName;
        this.phone = phone;
        this.email = email;
    }

    public Person(Person other) {
        this.fullName = other.fullName;
        this.phone = other.phone;
        this.email = other.email;
        this.labWorks = new ArrayList<>(other.labWorks);
    }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public List<LabWork> getLabWorks() { return labWorks; }
    public void setLabWorks(List<LabWork> labWorks) { this.labWorks = labWorks; }

    @Override
    public String toString() {
        return "Person{fullName='" + fullName + "', phone='" + phone + "', email='" + email + "'}";
    }
}