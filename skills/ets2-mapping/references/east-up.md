# East-up Xisha pass, 29 December 2026

The reference has east at the top and north to the left. I rotated each island by a quarter turn and fitted its center separately. Existing game lengths, wider vehicle clearances and the shorter-than-real separation from Yongxing are intentional. This is a schematic fit. Beidao is lower left, South Sand upper right and Yongxing farther right. The six water planes follow the chain. The extra eastern water panels from the old layout were retired. The water extent is finite and its outer edge can appear in high aerial views.

Use goto 464620;620;-153690;0;-1.1 for Beidao, goto 464558;220;-153805;0;-1.26 for the northwest branch, goto 464671;63;-154038;0;-1.57 for China Post and goto 465950;320;-154926;0;-1.1 for South Sand. Editor MCP bookmarks include branch and postal. The previous trace closed the loop and omitted the northwest track. Eight added blkw1md sections connect through a three-way prefab. Both arms use 3_blkw. The final beach landing remains sand. I inferred the branch alignment from the island outline and request. The supplied regional image does not resolve the track or individual building roofs.

## Ferry experiment

The F8 UI map initially showed both dashed routes but no South Sand anchor. Both definitions named rxx_s_sand as the second endpoint. Keeping the same prefab, price, distance and time, I overrode def/ferry/connection/rxx.nanhai.beidao_nanshazhou.sii in zzgpt development with conn.rxx_s_sand.rxx_beidao. The anchor appeared. Beidao still showed its own anchor. This is evidence to check for at least one outgoing definition on each port in this build.  Preserve the original mod priority. The other invalid connection for rxx_zhongjian is separate. Actual game travel remains untested.

## Editable depots

Compare a custom company you can drag with a fixed company in the same map version. The custom example referenced its prefab without a reciprocal slave entry. Its common item flags were clear. Removing only the slave entry still left fixed points. In this version the generated company retained 0x80000000 in the four-byte field after its bounds. Clearing that bit on the three specific company records made the load and job markers movable in the native editor. The node Locked field was already false. Never patch a different version by a hard-coded offset.  Both test drags were undone. After a native save all three company identities survived and the markers were still separate from their hidden bases.

China Post uses the local d_cust_1 custom example and PLA uses d_cust_5. Separate prefab keys prevent ambiguity on saves. The marked polygon is roughly 52 by 52 metres at its geographic outer bounds with a narrower entrance. The stock d_gen_whs7 warehouse has a 60 by 50 metre map-point envelope and fixed parking. It is a candidate for a wider site. The custom base is underground. A surface building matching the photo still needs a detailed reference and footprint check.


