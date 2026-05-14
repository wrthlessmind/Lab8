package org.example.model;

import java.util.ArrayList;
import java.util.List;

public class Group {
    private String groupName;
    private List<Person> students = new ArrayList<>();

    public Group() {}

    public Group(String groupName) {
        this.groupName = groupName;
    }

    public String getGroupName() { return groupName; }
    public void setGroupName(String groupName) { this.groupName = groupName; }
    public List<Person> getStudents() { return students; }
    public void setStudents(List<Person> students) { this.students = students; }
    public void addStudent(Person p) { students.add(p); }

    @Override
    public String toString() {
        return "Group{groupName='" + groupName + "', students=" + students + "}";
    }
}