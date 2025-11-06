The goal of this project is to create an iOS application called cnxn (pronounced “connection”). An Android version will be built soon after.

Imagine the following: you meet someone and would like to ask for their contact information, but are unsure how it will be received, so you don’t. This will never happen again after everyone is using cnxn. Before going into implementation details, let’s consider several use cases: 

1. The most obvious is dating. You see someone that you would like to get to know better, but you’re unsure of whether it’s mutual.
2. You’re a parent, and your child makes a new friend at the playground, and you meet their parents for the first time, but it’s awkward to ask for contact information to schedule a playdate.
3. You meet a professional contact, but don’t know how to follow-up: phone call? coffee? lunch?

There are two key elements:
1. How do you derisk that it’s mutual? Once it’s established that it’s mutual, it’s easier to figure out next steps.
2. How mutual is it and how do you find common ground? In the third example, it would be helpful for each party to not only be interested in further interaction, but also find common ground in the format/degree of interaction. Maybe one party wants a more minimal interaction (call or quick coffee), and the other party wants a more involved interaction (coffee or lunch).

cnxn will serve as the intermediary for these situations. Let’s consider them separately:
1. Establish mutuality without risk. Imagine the most challenging scenario: you walk by someone, find them attractive, and would want to speak to them. Before you get the chance, they’re gone. All you know is what they look like, where you saw them, and when. This step is critical, because without establishing the connection, no subsequent interactions are possible. Imagine another scenario: you’re a college student, and regularly see someone you’re interested in dating, but don’t know if they’re interested. If you approach them, and they aren’t interested, it could make subsequent encounters awkward. If you indicate interest via cnxn, they won’t know UNLESS they’re interested as well.
2. Find the common ground for the next interaction. Once the connection is established, this is simpler. The simplest form would be the people connect and figure it out themselves. There might be some additional steps to vet that it is fact the right person, etc. 

For now, let’s focus on establishing mutuality, thinking through one possible implementation. User wants to follow-up with someone, and the following happens:
1. They capture the time and place. This could be as simple as hitting a button in the app that logs the place & time.
2. They describe the other party and the situation. Maybe it’s “my son had a great time playing with your son in the sandbox“ or “our discussion about a possible collaboration sparked a ton of ideas I would love to follow-up on.”
3. This where the magic happens: both parties submit a description of the interaction (indicating interest in a follow-up). Behind the scenes, the similarity/complementarity of their descriptions is identified (utilizing their place/time info as well), and they are connected! If no match is found, the uninterested party is never the wiser.

Now to the implementation details:
1. The first step in the implementation is being able to capture the user’s place & time (from now on referred to as “placetime”) and details of the situation that can then be compared (likely on AWS). Given that the initial implementation is on iOS, it makes sense to use an on-device model (Foundation Models) to process the user’s description of the event. Maybe this is converted to both a streamlined text description and an embedding. This description plus placetime are passed to the AWS backend, and a search is initiated (scoped by placetime, followed by event description). The most basic version of this feature is a single view that allows the user to hit a button (that captures placetime) and then type or dictate a description. Once both are entered, they hit a second button. For testing purposes, the placetime and processed text description will be show at the bottom of the same view.
