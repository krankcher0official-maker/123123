# Procedural lightning
Source: https://create.roblox.com/docs/reference/engine/classes/Beam

Use a polyline with fixed endpoints, transverse seeded offsets and a sine envelope to taper displacement near endpoints. A single smooth Bézier beam is useful for energy ribbons but does not produce angular lightning. Share attachments between a narrow bright core and wider saturated body. FaceCamera makes the ribbon camera-facing; ZOffset separates layers. With constant color and transparency each straight link needs only one segment. More keypoints require more segments. Optional approved soft-edge texture can improve the outer silhouette; no asset ID is assumed here.

Prototype: 12 links + 2 short branches, 26 beams and 15 attachments in high mode; 6 links, 6 beams and 7 attachments in low mode. At most eight arcs per client. Geometry refreshes approximately every 75 ms; endpoints and fade update on Heartbeat. Duration defaults to 0.4 seconds. No instances are created in the update loop. The prototype uses a connection per transient arc, bounded by the cap; production persistent effects should share a scheduler. Do not equate instance counts with FPS.

## Usage
In a LocalScript, require Lightning and call Lightning.Play(startAttachment, endAttachment, {seed=42, duration=0.4, low=false}). Both attachments must already descend from Workspace. The returned optional handle exposes Destroy(). No gameplay or remote events are included. For aura integration, choose attachment pairs around the avatar and trigger sparse bursts during activation; do not spawn every frame. The module cancels when endpoints disappear, distance exceeds limits, or lifetime ends.

## Studio acceptance checklist (not yet executed)
- Test horizontal, vertical, moving and coincident endpoints; no NaN or detached branches.
- Destroy endpoint mid-effect; confirm root and connection are cleaned. Call Destroy twice.
- Spawn nine arcs; ninth must be rejected while eight are active. Verify a new arc can start after expiry.
- Compare low/high mode from multiple camera angles and on mobile; measure frame time and overdraw.
- Inspect visual readability; avoid rapid full-screen flashes. Provide reduced-effects setting.
- For production art, tune widths and colors against reference, add approved soft-edge texture and impact accents.
