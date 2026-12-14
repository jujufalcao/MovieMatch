# The Movie Match
## Table of Contents
1. Overview
2. Product Spec
3. Wireframes
4. App Demos

## Overview
### Description
The Movie Match app helps friends decide what movie to watch based on everyone's preferences. Each user swipes through different genres to select what they enjoy. The app compares everyone's selections and generates recommendations based on common interests. If users don't share any genres, the app suggests movies that combine different genres selected by the group.

### App Evaluation

- **Category**: Entertainment/Social
- **Mobile**: The app uses interactive swiping gestures to allow users to select their preferred movie genres. It uses real-time interaction to compare everyone's preferences and generate recommendations based on their selections. Push notifications could also alert users when recommendations are ready.
- **Story**: The app makes it easier for friends, couples, and families to decide what movie to watch together. It helps eliminate the frustration of searching for something everyone can agree on. It also encourages users to discover new movies they may not have watched or heard of. 
- **Market**: The app targets couples, families, groups of friends, basically anyone who loves movies. It has a broad potential user base because watching movies is a popular activity especially among groups. It helps groups find something everyone might enjoy instead of having to browse endlessly for something everyone is interested in.
- **Habit**: Users can open the app whenever they are looking for something to watch with a group of people. They can create new sessions to select different genre preferences, and discover new movies. Even though it may not be used daily, it can become a tool used by people who frequently watch movies together.
- **Scope**: The app is relatively manageable to develop with features such as genre selection, swiping, preference matching, and movie recommendations. A simplified version would allow users to create or join a group, select different genres from a list, and generate movie recommendations based on everyone's selections. If users don't share any common genres, the app could recommend titles that combine different genres selected by the group. The app has a clearly defined purpose: to help groups find movies that everyone is interested in watching. 

## Product Spec
### 1. User Stories (Required and Optional)

Required Must-have Stories
- [x] Users can view different movie genres and select the ones they enjoy watching.
- [x] Users can create or join a group so they can compare their movie preferences.
- [x] The app will compare the genres selected by each group member and make recommendations based on common interests. If there are no matching genres between members, it will find a combination of genres.
- [x] The app uses a movie database API to generate movie recommendations based on the group's preferences. Users will be able to view movie titles, posters, descriptions, and other basic information. 
- [x] Users can view and update their profile information and manage their account settings.


Optional Nice-to-have Stories
- [ ] Users can filter recommendations based on ratings, runtime, and other preferences.
- [ ] Users can view additional movie information such as its cast, trailer, and similar movies.
- [ ] Group members can vote on recommended movies to decide which one to they will watch. 
- [ ] Users can save movies they are interested in watching later so its easier to find.

### 2. Screen Archetypes
#### Required Screens
- Welcome/Login Screen: Users can log in to their account or select create account.
- Registration Screen: Users can create an account.
- Home Screen: Users can navigate to create/join a new group page.
- Create/Join Group Screen: Users can view the groups they have created or joined, access their existing groups, and navigate to create or join a new group.
- Genre Selection Screen: Users can swipe through different movie genres such as action, comedy, romance, drama, horror, and thriller. They can select the genres they are interested in watching.
- Group Preferences Screen: Users can see the genres selected by each group member and the comparison of thier preferences. 
- Movie Recommendation Screen: Users can browse list of recommended movies and see the movie posters, titles, ratings, and short descriptions.
- Profile Screen: Users can view and update their profile information, manage account settings, and log out.
#### Optional Screens
- Movie Details Screen: Users can see more information about a movie such as its cast, trailer, and release date.
- Watchlist Screen: Users can view and update movies they have saved to watch later.

### 3. Navigation
#### Tab Navigation (Tab to Screen)
- Home
- Discover (Optional)
- Profile
- Watchlist (Optional)

#### Flow Navigation (Screen to Screen)
- Welcome/Login Screen
    - => Home
- Registration Screen
    - => Home
- Home Screen
    - => Create/Join Group Screen
    - => Group Preferences Screen (for existing groups)
- Create/Join Group Screen
    - => Genre Selection Screen
- Genre Selection Screen
    - => Group Preferences Screen
- Group Preferences Screen
    - => Discover/Movie Recommendations Screen
- Discover/Movie Recommendations Screen
    - => Movie Details Screen (Optional)
- Movie Details Screen (Optional)
    - => Return to Discover/Movie Recommendations Screen
    - => Watchlist Screen (Optional)
- Watchlist Screen (Optional)
    - => Movie Details Screen (Optional) 
- Profile Screen
    - => Welcome/Login Screen (after logging out)

## Wireframes

<img src="MovieMatchWireframe.jpg" width=600>

## Sprint 1 App Demo
<img src="MovieMatchDemo1.gif" width=300>

## Final App Demo
[Watch the complete MovieMatch Demo](https://youtu.be/PhNM5cXQCo8)
