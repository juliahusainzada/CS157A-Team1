# CS157A-Team1

## StudySpotter

Team members: Julia Husainzada, Janet Chiem, Jay Timbol

StudySpotter is a web platform where users such as students and business owners can share and find accessible or hidden study locations near school campuses and local areas from a simple search through a constantly updated database. Sometimes, places can get too crowded and loud, not have enough seating, have a lack of outlets, and generally feel uncomfortable for students who need space to work. Students walk around aimlessly trying to find the perfect spot to study, only to waste their working time walking around, and in some occasions, never finding the right spot, settling for less than they deserve as the futures of humanity. StudySpotter will try to eliminate this time drain by making it easy and efficient for students to find not just the space they need, but a place they will want to spend their time working in.

The primary goal of this project is to help students in need of a good study spot find the right place where they can be productive and use their potential to the fullest. The system will collect data on noise levels, menu items, seating availability, outlet count, and the quality of the environment. Users will also be able to contribute by adding data into the databases about these study spots as fellow students or verified business owners. This will help people in need of a good place to find one quickly and easily that fits their preferences through a quick search, and help local businesses, parks and more promote their spaces.

Major stakeholders include students, who can connect, read, and share locations right for studying, and business owners, who manage spots such as cafes, gardens, libraries, and so on.

The innovation of this platform is to make studying more accessible and to create a community of students, for students, by students.

## Setup

Before running the project:

- Configure the MySQL URL, username, and password in `src/main/java/studyspotter/DatabaseConnection.java`
- Create and seed the database with `database/seed.sql`
- Set your Mapbox public access token in `src/main/webapp/js/mapbox-config.js` (shared by location search and both maps)
- Set your folder path for image storage in `src/main/webapp/WEB-INF/web.xml`
- The MySQL JDBC driver is included at `src/main/webapp/WEB-INF/lib/mysql-connector-j-26.7.0.jar`
