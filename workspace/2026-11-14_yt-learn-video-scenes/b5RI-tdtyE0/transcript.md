# Transcript: Claude + Blender Fixed AI Video's Biggest Problem

- Video: https://www.youtube.com/watch?v=b5RI-tdtyE0
- Channel: Artlist
- Length: 17:17
- Captions: Inggris (dibuat otomatis) (auto-generated: names, numbers and shortcuts may be misheard; check them against the frames)

## 00:00 Every shot started as grey boxes

**[00:05](https://youtu.be/b5RI-tdtyE0?t=5)** [music] [music] >> How's it going, guys? Every one of those shots that you just saw started as gray boxes in Blender, and I didn't model any of them myself. Claude did it all because here's one of the biggest problems with AI video right now. You know exactly what shot you want, two cars drifting up a spiral parking ramp, and the camera rises floor by floor perfectly in sync with them. So you type it out, and the camera goes the wrong way. There's multiple cars, and they

**[00:38](https://youtu.be/b5RI-tdtyE0?t=38)** skip different levels. You try again and again and again, and you're burning credits on shots that are never quite like the one in your head. So today I'm going to show you how to connect Claude to Blender, and we're going to build that one scene together from start to finish. We'll block out the shot in plain English and use that as a skeleton so your AI generations do exactly what you ask. And even if you've never opened Blender before in your life, this system still works. And stick around till the end because I'm going to be picking the winner from the motion graphics briefs you sent in the last video. Okay, let's get into it. First, let's get the setup

## 01:10 Setup: connect Claude to Blender and Artlist

**[01:11](https://youtu.be/b5RI-tdtyE0?t=71)** out of the way. That takes about a minute. We're connecting Claude to two things, Blender so that it can build the scene and Artlist so that it can make the images and the final video. First, if you don't have Blender yet, grab it from blender.org. It's completely free. Then go to the MCP server page on Blender Lab linked below, download the file, and drag it into Blender. Then drag it in a second time. The first drag adds it to Blender's extension library, and the second one actually installs the add-on. You'll see it show up in your add-ons as MCP. On that same page, download the Claude extension. It's a

**[01:45](https://youtu.be/b5RI-tdtyE0?t=105)** .mcpb file. [music] Just a note, this part only works in the Claude desktop app and not browser. Open settings, click desktop app, then extensions, and then drop the file right onto that page. Then fully quit Claude and reopen it. the window isn't enough. It's got to fully reset. Now if Claude still can't see Blender after all of this, this is almost always the reason why. Open Preferences, then Add-ons, expand MCP, and hit Start MCP Bridge Server. If it asks for online access, flip that on under System. Now with Blender

**[02:17](https://youtu.be/b5RI-tdtyE0?t=137)** connected, next let's add the Artlist MCP through the link [music] in the description as well. Copy the link, open your connectors, and add a custom one named Artlist and paste in the URL. That's it. Oh, and while you're there, in the settings under the capability section, add [music] this, star.artlist.io. Don't skip that one. You'll see why in a few minutes. So now to test it, ask Claude what it sees in your scene. If it says a cube, a camera, and a light, you're all set. Now real quick, the Blender connector itself costs nothing, but Claude is doing a lot of work inside

**[02:51](https://youtu.be/b5RI-tdtyE0?t=171)** of Blender for you, and that comes out of your Claude token usage. That said, it's way more efficient than you'd expect, so stick around to the very end of the video and I'll show you exactly what the whole thing cost me both in Artlist generation credits and in the Claude usage for all of the Blender

## 03:06 Describe your scene like a story

**[03:06](https://youtu.be/b5RI-tdtyE0?t=186)** work. Okay, so now let's get to work creating our first scene. If you've ever opened Blender before, you know the feeling. A gray cube, a hundred buttons, and no idea what to click. For so many people, this is where 3D creating ends. [music] But here's the thing. You don't have to touch any of these buttons. You just have to describe the scene. And I mean describe it as a synopsis of your story. Where are [music] we? What happens at the beginning? What's each different beat along the journey? What time of day is it? And what's the emotional result you want the audience to feel? Don't worry about textures [music] or making

**[03:37](https://youtu.be/b5RI-tdtyE0?t=217)** anything look pretty. Gray boxes are perfect. For context, this is my literal first prompt to Claude to get started on this build. The basic idea is somebody getting into a car, some impossible fluid dynamic camera moves, over-the-top intense drift scenes where the cars are coming right at the camera. And the hero shot that I really wanted was popping a beer bottle cap on the spoiler of the car crossing the finish line. This is one of those scenes that you can only dream of with some elements that would be extremely [music] dangerous to film in real life. Okay, so now after giving it that really detailed

## 04:06 Claude builds the grey-box scene

**[04:07](https://youtu.be/b5RI-tdtyE0?t=247)** description, all I have to do is say, give me a very low poly blocked out version of this scene. Gray clay render style with the only colored elements being for important details and to help distinguish between different cars and different people. And once you hit go, Claude gets to work building it right inside of Blender. It's not pretty and it's not supposed to be. It's just the skeleton for how everything else is going to look later. And the best part is that now I can look at what my scene is actually going to look like before I actually generate it. How is the timing? How does it look when each shot cuts

**[04:40](https://youtu.be/b5RI-tdtyE0?t=280)** from one to the other? For example, I can already tell that this section of the person getting into the car from the beginning is way too fast. No human can actually get into [music] a car that quickly. Plus, these bolt action camera movements at the beginning are coming across way more like zoom blurs than robotic camera moves. Normally at this stage, I wouldn't generate because I know that it wouldn't look right, but I actually went to the trouble of generating those versions so that you can see how those blocked out sections look when they translate into actual generated footage. But like I said, this is something that you could probably

**[05:14](https://youtu.be/b5RI-tdtyE0?t=314)** already see as a problem from the beginning and you don't need to generate it yourself. This is also a great time to catch certain problems that are a little bit more obvious too. Like in this shot for example of the spiral ramp, you can see that we only see the purple car moving up the ramp, but technically the other yellow car is in view. It's just hidden beneath the ramp here. And if the camera can't see it, Sea Dance won't be able to either. So you have to [music] fix it here at this stage. But making these sorts of changes is super easy. Just ask it to make specific [music] changes based on the context and also reference what frame of the timeline you're talking about.

**[05:47](https://youtu.be/b5RI-tdtyE0?t=347)** Everything is good, but at frame 505 onwards, I can't see the yellow car. It needs [music] to be clearly visible and in front of the purple car. And if you give Claude access to one specific folder, it'll actually even export screenshots and versions of the video to double check its own work and make sure that everything looks correct. Once you like the way that your scene looks, either export it yourself or just tell Claude to. Okay, so now it's time to

## 06:11 Turning the blocking into an AI video

**[06:12](https://youtu.be/b5RI-tdtyE0?t=372)** actually generate this. So we're actually going to use that clay mat render we just created as a video reference inside of Artlist using Seedance 2.5. Then in order to get our prompt, I'll feed that same clay render video that we just exported into Claude plus all of my character reference sheets as well and tell it who should be who. This is the hero character. This is the [music] rival character. This is the girl blowing the bubble at the start line plus each car and who should be driving it. I don't have to start a new chat for my generation. The same Claude chat that's been [music] building the scene in Blender is the one writing my

**[06:44](https://youtu.be/b5RI-tdtyE0?t=404)** prompt for Artlist. It already knows every shot. It built everything out itself. In fact, because it knows where every pixel and polygon is, it probably [music] knows my scene more intimately than even I do right now. But we'll also re-emphasize some things and highlight the specific look and feel that we're going for. Plus if you have any reference images of a location that you want to emulate. Now one of the biggest time-saving tips is that Artlist makes this super easy by allowing you to provide character tags and reference sheets as taggable people. So if you feed that character set of names into Claude, you can get a prompt back with

**[07:16](https://youtu.be/b5RI-tdtyE0?t=436)** those tags loaded so that when we throw in our video and then just paste in the prompt to Artlist, all of the references auto-populate and auto-tag without having to upload anything else. So fast.

## 07:28 The first generation

**[07:28](https://youtu.be/b5RI-tdtyE0?t=448)** So now we're ready to see what this first generation looks like. We're not quite done yet. There's still some more tricks that we can throw at it, but I wanted to show you what it looks like at this stage [music] of the process and then we can compare it to what that same generation looks like without the blocking reference video before we get into the final polish and detail work. Okay, so here's our drift race scene so far. >> [music]

**[08:18](https://youtu.be/b5RI-tdtyE0?t=498)** >> Honestly, that was pretty decent. And you can see how ridiculously close it came to the reference blocking. It's beat for beat, frame for frame. Now there's one or two things that I want to change, like that moment at the end. The bottle pop didn't quite hit for me. But first, let's take a look at how just the

## 08:32 Same prompt without the Blender blocking

**[08:33](https://youtu.be/b5RI-tdtyE0?t=513)** straight-up [music] text and image references version compared without referencing the Blender Skeleton video to guide the process. [music]

**[09:10](https://youtu.be/b5RI-tdtyE0?t=550)** So you can probably see why the reference video is so important. You can see right off the bat that some elements are way different than what I had envisioned. First of all, he gets in the car facing the wrong way, and then the camera's on the wrong side until this camera move isn't really that impressive now. Now I do like these two back-to-back shots here entering the parking garage, but then it completely loses it with the car losing control here. Totally not what I wanted, and it doesn't make sense going into this next shot. And then the spiral ramp shots, there's [music] too many cars here in the wrong places, and none of this makes any sense. Then the girl at the end here

**[09:43](https://youtu.be/b5RI-tdtyE0?t=583)** just holds up the bottle, and it pops without even being hit by the car. But

## 09:48 Fix only the sections you don't like

**[09:48](https://youtu.be/b5RI-tdtyE0?t=588)** now we can see the actual benefit to using this Blender workflow. Here's some things that we can do to clean up our blocked generation version even more. Let's say that we've got our entire video done, and we actually liked everything except for these three sections. If the problem is with the prompt, then I can address that with Claude pretty quickly. But if I needed to reanimate certain sections or make bigger structural changes, I can do that to the animation itself. For example, I don't like this section here with the girl at the end. It's okay, but I'm realizing it's way more in line with her character if she's bored and

**[10:20](https://youtu.be/b5RI-tdtyE0?t=620)** disinterested like she was at the very start. So I want her to be on her phone again and just casually hold up the bottle for one of the car spoilers [music] to clip at the finish line. It feels like a book ending of her character with something that makes a lot more sense. So I literally just typed in all of those instructions into Claude, giving it the specific frames where these changes should actually happen. And I got back a great scene, but with a really specific problem. This is a great opportunity to highlight that if you have anything that looks wonky or obviously wrong in your Blender version, call it out and get Blender to change

**[10:52](https://youtu.be/b5RI-tdtyE0?t=652)** it. Something like this, for example, where her elbow is all wrong in the Blender version. When we bring it into C Dance, it literally gives her the same bend in her elbow and gives this gross gazelle leg type look. This shows exactly how much C Dance will respect your clay renders, which can be both a good thing and a bad thing depending on how your clay renders look. It's a good rule of thumb to know that if you want C Dance to have more rigid adherence to your visual skeleton, ask Claude to make it more clear and exact in terms of geometry. But if you wanted to give your

**[11:24](https://youtu.be/b5RI-tdtyE0?t=684)** generation more freedom, make your elements simpler and less defined. Now, because I like the way that everything looked before, I don't have to work with that full scene again. I can literally just take that clay mat version of the video into Premiere Pro, cut it down to just the sections using scene edit detection to help make cuts, and now export out the video with the new references with [music] just these three cuts. Now I can bring this shorter version of the video into Claude and ask it to give me a new prompt based on the same reference structure so that I could

**[11:56](https://youtu.be/b5RI-tdtyE0?t=716)** get a new video with just these three scenes. Paste in that new video and the new prompt, which has the same tags as our other character sheets from before, and generate it from here. If you're not sure how a section will come across, generate it at 480p in draft mode. That's 800 credits to see 4 seconds instead of 30,000 to see [music] a full 30 seconds at 1080p. Not even close. And once you know that it works, then you just re-render it at full quality. And I've got an entire video covering every detail of draft mode if that's what you need. Now, download the generation, paste those sections into your editor,

**[12:30](https://youtu.be/b5RI-tdtyE0?t=750)** swap out these sections, and you're good to go. But here's the biggest piece of

## 12:33 The missing piece: music

**[12:34](https://youtu.be/b5RI-tdtyE0?t=754)** the puzzle. Honestly, the generation is [music] great, but nothing is compared to the single best thing that you can do for your edit. Let me play this finished combined video version here and see if you can tell me what's missing. It looks good. It sounds good, but it's not driving the story. The thing that we're missing that didn't come from the C Dance generation was the music. That came from the Artlist stock library,

**[13:08](https://youtu.be/b5RI-tdtyE0?t=788)** which was this track that honestly fit the bill perfectly. And remember when I said to add the star.artlist.io tag in your Claude settings? That was so that I could ask Claude to search the Artlist stock music library and place in the perfect track for this drift racing scene. And it found the track, downloaded it, and placed it into the Blender project file so that I could hear what the music sounded like while watching the blocked out scene. [music]

**[13:52](https://youtu.be/b5RI-tdtyE0?t=832)** [music] [music]

## 14:03 4 things that tripped me up

**[14:03](https://youtu.be/b5RI-tdtyE0?t=843)** Now, while the system is great, it's not perfect. So here's what tripped me up in this one so that it doesn't trip you up as well. One, if things look alike in your blocking, C Dance can mix them up. My two cars kept swapping bodies halfway through the race. The fix for that was actually not just giving them different colors, but also slightly different shapes. One had a more sloped back [music] and a single stripe for the taillight, the other with a trunk and four round taillights. Number two, tiny moments can get skipped. The first time that I wanted this ball cap moment to happen, [music] the car drove right past her and didn't even hit it. Once Claude made the cap bigger and bright red and

**[14:36](https://youtu.be/b5RI-tdtyE0?t=876)** even moved the camera close enough to actually see it hit, that's when Sea Dance really started [music] to latch onto it. Number three, more prompt isn't necessarily better. I tried doubling the length of my prompt to make it even more detailed, and the result is that it actually got weirder. Around 12 to 13,000 characters seemed to be the sweet spot for me. And along that line, number four is that the more people that you try to pack into your scene, the more that it takes context and attention away from Sea Dance, from potentially your more mean characters. [music] So if you start to notice that there's drift in your character's appearance, try to

**[15:08](https://youtu.be/b5RI-tdtyE0?t=908)** reduce the number of people and complex objects in your background that Sea Dance has [music] to pay attention to. And honestly, if your shot is just one simple camera move on one subject, feel free to skip all of this and just prompt it. This workflow is for when timing and a bunch of moving parts and a really specific camera path really matter.

## 15:26 What the whole scene cost

**[15:26](https://youtu.be/b5RI-tdtyE0?t=926)** Okay, so now it's time to show you what this all actually cost. Just a reminder, Blender is free. The Blender connector is free. The part that cost you something is Claude doing all of that work inside of Blender, and that comes straight out of your Claude usage tokens. And I did a lot. It built the streets, it built the parking garage, it built the roof, and animated both cars and set up every camera, and I asked for four rounds of changes. And it didn't just make each individual scene, it created an entire world where this all happened in one continuous move, except for this little jump start here at the

**[16:00](https://youtu.be/b5RI-tdtyE0?t=960)** very beginning to line up with timing. Now, I'm not paying on a per-use basis. I'm on a Claude Max 5 plan. Nobody uses 100% of their plan, so I'm assuming as a really aggressive user, about 80% usage. Then I looked at what share of all that work this scene used, and all of that Blender work came to a dollar and 26 [music] cents. On the Artlist side, I'm actually keeping it in credits because the value actually varies a lot more widely depending on your plan and your currency. So I did one 30-second generation in C Dance 2.5 at 1080p. That's about 3,000 credits. Then the

**[16:33](https://youtu.be/b5RI-tdtyE0?t=993)** three sections that I wanted to fix came out to about 6 seconds when I put them all together, and I ran that twice to get what I needed at 6,000 credits each. So another 12,000, that's 42,000 credits for the whole scene. In my last video, I

## 16:46 Motion graphics brief winner

**[16:47](https://youtu.be/b5RI-tdtyE0?t=1007)** asked you to drop a motion graphics brief in the comments, and I said I'd actually build some of them with Claude and After Effects and show them back to you guys and choose a winner. You guys did not hold back. These are a few of my favorites, but the one that actually won is this one here. If you see your name on screen, this is you. You're the winner of our challenge, and I've already sent you a contact message so that you can sign [music] up for your free year of Artlist. And if you wanted to keep learning how to make better AI videos, YouTube thinks that you're going to like this video right here. I'll see you over there.
