# Transcript: Create a Walk Cycle animation in Blender

- Video: https://www.youtube.com/watch?v=SLh3hUIxv1s
- Channel: Pierrick Picaut
- Length: 19:05
- Captions: Inggris (dibuat otomatis) (auto-generated: names, numbers and shortcuts may be misheard; check them against the frames)

## 00:00 intro

**[00:00](https://youtu.be/SLh3hUIxv1s?t=0)** Hi everyone, this is Pierrick from P2 Design. A new version of Blender just released today and I thought that would be nice to make a little animation with it. In this video, we'll do this simple walk cycle. If you're a beginner, it's a great exercise to practice and warm up, focusing on the most important poses without the struggle of the graph editor. Pause the video and capture the following references and let's get started.

## 00:48 Free rig

**[00:48](https://youtu.be/SLh3hUIxv1s?t=48)** To follow along, you can get any of my character rig for free. Or if you want to support my work, you can pay $15. You will find the page with the different characters rig. The first one on the mannequin's rig we're going to use. You will find what we need under rig download. There are two zipped files and I advise you to use the latest one called P2M library 5x. Once you download the zipped file, unzip it in a dedicated folder. The zip file include the four different rigs along with some asset

**[01:21](https://youtu.be/SLh3hUIxv1s?t=81)** libraries informations. You can link the

## 01:22 Character’s library

**[01:24](https://youtu.be/SLh3hUIxv1s?t=84)** characters you want to work with directly or we can add it to our asset library. Go to edit preferences and file path. You should find a tab called asset libraries in which we can load our new rigs. I've done that before obviously, so I will remove them so that we start the same way. On the right hand side of the panel, you will find a plus button. Just click it. It open a file browser. Just go to the folder you unzipped the characters in. You can confirm by clicking on the add asset library. A new

**[01:56](https://youtu.be/SLh3hUIxv1s?t=116)** asset library has been created named after the folder we selected. Let's make some space and remove everything in the 3D view. We can create a new window and open the asset browser. The asset browser is generally overcrowded, but we can filter to only display the library we just loaded. Here you will find a folder per character. We will use the regular character. You can find sub folder to filter between the rig and the pose library. To make sure we properly

## 02:27 Linking the character

**[02:28](https://youtu.be/SLh3hUIxv1s?t=148)** link our character in the import setting option, we'll use link. From there, we can simply drag and drop our character rig directly into our Blender scene. It works exactly as if we linked the character in the scene. To expose our character rig, we need to right click on its collection, go to library override, make selected, and content. We can now

## 02:52 Getting started

**[02:52](https://youtu.be/SLh3hUIxv1s?t=172)** select our character rig, press Ctrl Tab to enter pose mode. In the bottom right corner of your 3D view, you should have a little arrow. Click it to open the pose library. From there, we can filter the poses by only enabling the regular character poses. A new tab for our regular character just appear in which we can find his dedicated poses. It only features hand poses. Make sure you have no bones selected and from there, you can easily apply any of those poses by simply left clicking on it. For the walk

**[03:26](https://youtu.be/SLh3hUIxv1s?t=206)** cycle, I'm going to use a relaxed closed hand. To apply it to the opposite hand, I can hold Ctrl and left click on the pose. We can now close the asset browser and close the asset library, replace the timeline by the action editor, switch mode from dope sheet to action editor, create a new action, give it a relevant name, and create a new slot that will automatically be assigned to our armature. A basic walk cycle is generally animated over a second, so I can go on frame 24 and press control end

**[04:00](https://youtu.be/SLh3hUIxv1s?t=240)** to set the end frame, assuming that we're using 24 frame per second as a frame rate. In the action editor under view, we can enable the playback controls. And finally, to keep our action as clean as possible, we can go to edit, preferences, animation, and enable the option only insert available. This will prevent Blender from creating new keys like unlocked channels, for example. From there, we can select any bone on our character, press K, and choose whole character. It creates a key

**[04:35](https://youtu.be/SLh3hUIxv1s?t=275)** on the available transform channels along with all the custom properties. Finally, to expose our rig UI, we need to open the text editor. There you will find the linked rig UI text file. Just open it and run the script. We can now start animating. The character default

## 04:51 First pose

**[04:53](https://youtu.be/SLh3hUIxv1s?t=293)** setup is ideal for walk cycles. You don't need to switch any mechanism. Since we'll keep the exercise as simple as possible, we'll only work on the torso, legs, and arms. You can solo those controllers collection by clicking the little star icon next to the collection name. And don't do as I did, don't forget to enable the auto record for the keys. Let's build the first pose. Now, what you need to understand is that we don't need our poses to be perfect right away. We'll refine our poses as we go along. The first pose is

**[05:28](https://youtu.be/SLh3hUIxv1s?t=328)** the contact pose. It's the moment where the front foot touch the ground, generally with the heel. To keep it simple, we can push one leg back and the other forward, raise the heel of the back foot, and raise the toes of the front foot. We can lower a bit the center of gravity to be able to spread the legs a little more. To keep the exercise simple, don't choose the center of gravity or torso controller to rotate the character torso. The hips and chest move the opposite way. We call it

**[06:02](https://youtu.be/SLh3hUIxv1s?t=362)** contrapposto. Let's start with the hips and twist them so that they point to our character's right side and give more range to our legs. We can now rotate the chest the opposite way. You can consider the contact pose as the extreme for the legs and the arms. It's the time where the hands and feet are further away from the body. When you pose the arms, make sure that you also pose the shoulders and adjust the pose of each joint, the arm, forearm, and wrist. See how the character feels like he's leaning

**[06:37](https://youtu.be/SLh3hUIxv1s?t=397)** backward because of his relaxed pose. To fix that, we can use the center of gravity or torso. We don't want to rotate it side to side, but we can rotate the character forward using it. This is our base pose. I will give it some tweaks just to reduce a bit the amplitude of the arm, as it feels like my character is walking really fast. I want something a little more relaxed. And since I'm a professional animator, I forgot to enable the auto kings. And as I move on to the next key, I will lose my pose. So, I'm going to

**[07:12](https://youtu.be/SLh3hUIxv1s?t=432)** fix that and move on. One thing I advise you to do, too, is to slightly push the foot inward based on their rest pose. When we walk, our feet tend to go one in front of the other. For a feminine walk, you will exaggerate that. If you're animating a big guy, a giant, or whatever, you will spread the feet more. So, for such a regular guy, I just want to slightly push them inside. Also, you can slightly twist the arms so that the biceps feels more natural.

**[07:46](https://youtu.be/SLh3hUIxv1s?t=466)** Your elbows are not perfectly pointing backward. They are slightly pointing to the outside. And now it feels a little more natural. With our first pose created, we can select all our keys, press shift D to duplicate them, and move them to frame 30. I move them to frame 12 because unfortunately I need to wear glasses. Select all the controllers, press control C to copy the pose, and control shift V to paste the mirrored pose. If we play the animation, we can see we have some interpolation

**[08:18](https://youtu.be/SLh3hUIxv1s?t=498)** between those keys, so we can select them all and press T and choose constant. Finally, we can select our first keys, duplicate them, and move them to frame 25. Again, I need to wear my glasses. The first pose we created

## 08:31 Passing pose

**[08:32](https://youtu.be/SLh3hUIxv1s?t=512)** was the contact pose where the feet are the furthest away one from the other. The next pose is the passing pose where the feet are all of the closest one to the other. And by the way, if you're enjoying this content so far, please consider leaving a like, a nice comment, and subscribe. The passing pose occurs halfway through the step. So, it should occur six frames later than the first step on frame seven. I started on frame six. I will fix that later on. You get it. First, we want to flatten the front foot and move it so that it's beneath our character. That's also the time

**[09:07](https://youtu.be/SLh3hUIxv1s?t=547)** where our weight will be mostly on that passing foot. So, from the front view, I need to push the center of gravity of the torso controller to the right on that left foot. I will select the hips and press alt R to cancel the rotation. I want to reset the rotation as it's a pretty neutral pose for the hips twist-wise. We can bring the back foot forward so that it's almost aligned with the foot contacting the ground. When we walk, we try to waste as less energy as

**[09:41](https://youtu.be/SLh3hUIxv1s?t=581)** possible. So, keep the foot as close to the ground as possible. Push the character up a little bit. And now we can adjust the other part of the body. We should cancel the rotation of the torso, too, because it's a neutral pose, and it's also the time where the arms are crossing the body. What you want to do is to make them drag a little bit. Think of it as adding a bit of delay on the arms. So, the arm that was on the back is slightly on the back, and the arm coming from the front is slightly

**[10:15](https://youtu.be/SLh3hUIxv1s?t=615)** bent toward the front. We want the supporting leg to be as straight as possible. Don't hesitate to move the center of gravity toward that leg. That will induce pressure to the hips, so we want to raise the hips on the supporting leg. I'm pretty satisfied with the pose, so I will select all the controllers, press Ctrl C to copy their pose, go 12 frames later, and press Ctrl Shift V to paste the mirrored pose. Seems like we finally have a walk going on. And that's the time I realized I didn't

**[10:50](https://youtu.be/SLh3hUIxv1s?t=650)** position my keys properly, so I will offset them by one key. So, we have a key on frame 1, 7, 13, 19, and 25. Before we create the next poses, we can

## 11:00 Up/Push pose

**[11:01](https://youtu.be/SLh3hUIxv1s?t=661)** give colors to our existing keys. Just select your key frames and press the R shortcut. The key frame type has no influence on your Blender file. It doesn't matter what you choose. That rule, though, don't apply to the generated type. This one is used by some add-ons, but it's not the topic of that lesson. So, I will just give my contact pose and my passing pose different colors so that it's a little easier to identify them. Now, in between those poses, we have to create two different poses, the up and down pose. After the

**[11:37](https://youtu.be/SLh3hUIxv1s?t=697)** first passing pose on frame 10, we have the up pose. There is a fantastic tool to interpolate a pose between two poses. It's a break downer. I select all my controllers and I then press shift E. When I move the mouse cursor to the right or the left, the current pose will blend toward next or previous pose. It's a fantastic tool, so let me know in the comment if you would like a dedicated tutorial. Here, I will only be using it on the left foot, the contacting foot,

**[12:10](https://youtu.be/SLh3hUIxv1s?t=730)** to get an accurate position. I select the foot, press shift E, and I don't move the mouse cursor since I want this foot to be right in the middle of the neighboring poses. Because during a walk, the foot on the ground has a linear speed. From there, we can work on the pose. So, basically, it's the moment where the character is the highest. I raise the heel a little bit. Now, I will push my character up. As we push on the leg, the center of gravity will move toward the other side. So, we can

**[12:42](https://youtu.be/SLh3hUIxv1s?t=762)** slightly push the character to his right. Then, we can move the front foot a bit forward. We keep it close to the ground because we don't want to waste energy raising the foot too high. Note that I never use the foot controller to rotate it. I always use the heel controller. You could use both, but when you start mixing different controllers to perform the same pose, it becomes harder to edit. So, generally, when I'm animating a walk or a run cycle, I just use the heel controller to rotate the

**[13:18](https://youtu.be/SLh3hUIxv1s?t=798)** foot forward and backward. Now, when it comes to the hips, chest, and arms, I I kind of blend between the previous and next pose. The hips start to twist toward the front leg while the chest twist the opposite side, but it's very subtle yet. Don't forget to check out the reference if you have some difficulties. The arm swinging forward is slightly straighter while the arm swinging backward is slightly bent. From there a lot goes into fine-tuning

**[13:53](https://youtu.be/SLh3hUIxv1s?t=833)** the pose. So, it's hard to explain what to do what not to do. It's just a feeling and also comparing it to the reference I may have. I was obviously not using the reference I provided because it didn't exist before I've done it, but you can easily find a real-life walk cycle references on YouTube by simply typing in walk cycle. As usual, once I'm happy with the pose, I will copy and paste it mirrored 12 frames later. It already feels like we're close

**[14:27](https://youtu.be/SLh3hUIxv1s?t=867)** to a full walk cycle. We're only left with one key pose to be created, the down pose. This is the final step of our

## 14:34 Down pose

**[14:36](https://youtu.be/SLh3hUIxv1s?t=876)** walk cycle. It's the down pose. It's the moment the character's is the lowest just after the contacting pose. It's the moment we absorb the weight, the full forward of the step. As we did before, I will use the breakdowner with shift E to move the front foot, the contacting foot, right in the middle of the previous and next pose. I will make sure it's flat-footed, so I will clear the rotation on the toes and on the heel, and then I will lower the center of gravity. I will push the

**[15:11](https://youtu.be/SLh3hUIxv1s?t=911)** back foot as far as I can because it's the last pose before this foot leaves the ground. So, it's not supporting that much weight anymore, so we can bend it a little more by rotating the heel. Basically, the straighter your leg, the more you're pushing with it. And the down pose is the little exception where the front foot is supporting the whole weight just after we land. That's why there's this down pose. And this is where you use the more energy in your walk. If you've ever done squats or

**[15:46](https://youtu.be/SLh3hUIxv1s?t=946)** fronts at the gym, having your leg straight is not the hardest part. It's way harder to support your weight whenever your legs are bent. Regarding the chest, this pose is pretty similar to the previous one. I just like to slightly push the rotation a little further and do the same with the arm. Keep the pose, but just push it slightly more forward for the forward arm and slightly more backward for the backward arm. Basically, the motion of the arms is slowing down before swinging the

**[16:21](https://youtu.be/SLh3hUIxv1s?t=981)** opposite direction. And this is what we're creating by having pretty similar poses. I will push that a little more here and there. And once I'm happy with the result, as usual, I will copy the whole pose and paste it mirror 12 frames later. I'm also giving the up and down poses a color just for the sake of presentation. And here we are with our base walk cycle. Now, obviously, there's a lot more we could do. But as you can see, we can get a pretty satisfying blocking of

**[16:55](https://youtu.be/SLh3hUIxv1s?t=1015)** the animation pretty easily. And that's a great exercise. Now, if you want to

## 16:59 Final touch

**[17:00](https://youtu.be/SLh3hUIxv1s?t=1020)** learn how to create a very detailed walk cycle with all the steps, the secondary motion, the full polish with the graph editor, check out my course Alive. And if you want to learn how to rig this kind of character, check out the art of effective rigging. All right, enough self-promotion, but you know, everyone got bills to pay. The final touch I'd like to give is to work a bit on the feet. When the feet are on the ground, they move in a straight line, but when they are in the air, they should rotate a bit and swing to the side. On the

**[17:35](https://youtu.be/SLh3hUIxv1s?t=1055)** passing pose, I will push the foot slightly to the side, and I will slightly twist it inward. Depending on the person, it can twist outward, inward, it can rotate also. Then, before the contacting pose, I will rotate the foot around the Z axis so that it points out a little bit, and I will then exaggerate this rotation on the contact pose. So, basically, as the heel contacts the ground, the foot is slightly rotated outward. And as the foot gets flattened,

**[18:10](https://youtu.be/SLh3hUIxv1s?t=1090)** it also gets straighter. Then, I can copy-paste the different poses to the mirrored poses. This is a little detail, but those slight rotation will make it feels more organic, less robotic. So, if you're a beginner starting with a walk cycle, at first, just make it feels right. And once you're done with that, check a real-life reference, check how the feet and hands [music] rotate, and add those little details to your poses, and your walk will feel way more natural.

**[18:45](https://youtu.be/SLh3hUIxv1s?t=1125)** This is the end of this tutorial. I hope you enjoyed it, and I'll see you very, very soon.
