package org.example.service;

import org.example.model.Group;
import org.example.model.LabWork;
import org.example.model.Person;

import java.util.ArrayList;
import java.util.List;

public class FacultyService {

    private static List<Group> facultyGroups = new ArrayList<>();

    static {
        Group g1 = new Group("123456");
        g1.addStudent(new Person("Иванова Анна Сергеевна", "+375291234567", "anna@gmail.com"));
        g1.addStudent(new Person("Петров Иван Николаевич", "+375331114534", "ivan@gmail.com"));
        g1.addStudent(new Person("Сидоров Николай Павлович", "+375299873458", "nikolai@gmail.com"));
        facultyGroups.add(g1);
    }

    public static List<Group> getAllGroups() { return facultyGroups; }

    public static void addGroup(Group group) {
        Group newGroup = new Group(group.getGroupName());
        for (Person p : group.getStudents()) newGroup.addStudent(new Person(p));
        facultyGroups.add(newGroup);
    }

    public static void removeGroup(String groupName) {
        facultyGroups.removeIf(g -> g.getGroupName().equals(groupName));
    }

    public static Group findGroupByName(String name) {
        return facultyGroups.stream()
                .filter(g -> g.getGroupName().equals(name))
                .findFirst().orElse(null);
    }

    public static void addStudentToGroup(String groupName, Person person) {
        Group group = findGroupByName(groupName);
        if (group != null) group.addStudent(new Person(person));
    }

    public static void removeStudentFromGroup(String groupName, String fullName) {
        Group group = findGroupByName(groupName);
        if (group != null)
            group.getStudents().removeIf(p -> p.getFullName().equals(fullName));
    }

    public static void updateStudentPhone(String groupName, String fullName, String newPhone) {
        Person p = findStudent(groupName, fullName);
        if (p != null) p.setPhone(newPhone);
    }

    public static void updateStudentEmail(String groupName, String fullName, String newEmail) {
        Person p = findStudent(groupName, fullName);
        if (p != null) p.setEmail(newEmail);
    }

    private static Person findStudent(String groupName, String fullName) {
        Group group = findGroupByName(groupName);
        if (group == null) return null;
        return group.getStudents().stream()
                .filter(p -> p.getFullName().equals(fullName))
                .findFirst().orElse(null);
    }

    public static void addLabsToGroup(String groupName, List<LabWork> labs) {
        Group group = findGroupByName(groupName);
        if (group != null)
            for (Person student : group.getStudents())
                addLabsToStudent(student, labs);
    }

    public static void addLabsToStudents(String groupName, List<String> studentNames, List<LabWork> labs) {
        Group group = findGroupByName(groupName);
        if (group != null)
            for (Person student : group.getStudents())
                if (studentNames.contains(student.getFullName()))
                    addLabsToStudent(student, labs);
    }

    public static void removeLabsFromGroup(String groupName, List<String> labTitles) {
        Group group = findGroupByName(groupName);
        if (group != null)
            for (Person student : group.getStudents())
                removeLabsFromStudent(student, labTitles);
    }

    public static void removeLabsFromStudents(String groupName, List<String> studentNames, List<String> labTitles) {
        Group group = findGroupByName(groupName);
        if (group != null)
            for (Person student : group.getStudents())
                if (studentNames.contains(student.getFullName()))
                    removeLabsFromStudent(student, labTitles);
    }

    public static void updateLabDescription(String groupName, String labTitle, String newDesc) {
        Group group = findGroupByName(groupName);
        if (group != null)
            for (Person student : group.getStudents())
                for (LabWork lab : student.getLabWorks())
                    if (lab.getTitle().equals(labTitle))
                        lab.setDescription(newDesc);
    }

    public static void clearLabsForGroup(String groupName) {
        Group group = findGroupByName(groupName);
        if (group != null)
            for (Person student : group.getStudents())
                student.setLabWorks(new ArrayList<>());
    }

    private static void addLabsToStudent(Person student, List<LabWork> labs) {
        for (LabWork newLab : labs) {
            boolean exists = student.getLabWorks().stream()
                    .anyMatch(l -> l.getTitle().equals(newLab.getTitle()));
            if (!exists) student.getLabWorks().add(new LabWork(newLab.getTitle(), newLab.getDescription()));
        }
    }

    private static void removeLabsFromStudent(Person student, List<String> titles) {
        student.getLabWorks().removeIf(l -> titles.contains(l.getTitle()));
    }
}