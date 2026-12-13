--!nonstrict
-- Physical-pixel reflow: never shrink a 1280-wide desktop UI onto a phone.
local Responsive = {}
local function box(o,x,y,w,h)
 o.Position=UDim2.fromOffset(x,y);o.Size=UDim2.fromOffset(w,h)
end
local function text(o,size) o.TextSize=size;o.TextWrapped=true end
local function panelText(panel,width,height)
 for _,o in panel:GetChildren() do
  if o:IsA("TextLabel") then
   local caption=string.find(o.Text,"CASH") or string.find(o.Text,"MENACE") or o.Text=="YOUR CHILD" or o.Text=="DEFENCE"
   if caption then box(o,12,5,width-20,14);text(o,11)
   elseif o.Position.Y.Offset>=50 then box(o,12,height-17,width-20,14);text(o,11)
   else box(o,12,21,width-20,height-23);text(o,if width<180 then 13 else 16) end
  elseif o:IsA("Frame") then o.Visible=false end
 end
end
function Responsive.apply(screen,canvas,scale,hud,shop,targeting,controls,notices)
 local available=screen.AbsoluteSize
 if available.X<100 or available.Y<100 then available=workspace.CurrentCamera.ViewportSize end
	 local w,h=available.X,available.Y
	 local portrait=w<h or w<465
	 local shortLandscape=not portrait and h<480
	 scale.Scale=1;canvas.Size=UDim2.fromScale(1,1)
	 if not hud then return end
	 local compact=w<1000
 local cw=if portrait then (w-24)/2 else math.min(148,(w-32)/6)
 -- CoreUISafeInsets already excludes device and top bar bounds.
 hud.root.Position=UDim2.fromOffset(0,8)
	 local cash,menace,activity=hud.cashValue.Parent,hud.menaceValue.Parent,hud.activityValue.Parent
	 box(cash,8,0,cw,54);box(menace,16+cw,0,cw,54)
	 panelText(cash,cw,54);panelText(menace,cw,54)
	 -- The compact activity pill has one value line; the item is shown in SHOP.
	 -- Do not classify this detail from its already-reflowed Y position.
	 hud.itemValue.Visible=false
	 if portrait then
	  activity.AnchorPoint=Vector2.zero;box(activity,8,62,cw,54);panelText(activity,cw,54)
	  hud.protection.AnchorPoint=Vector2.zero;box(hud.protection,16+cw,62,cw,54);panelText(hud.protection,cw,54)
  box(hud.firstMinute,8,124,w-16,78)
 else
  local ax=24+cw*2;local aw=math.min(260,(w-ax-16)*.55)
  activity.AnchorPoint=Vector2.zero;box(activity,ax,0,aw,54);panelText(activity,aw,54)
  hud.protection.AnchorPoint=Vector2.zero;box(hud.protection,ax+aw+8,0,w-ax-aw-16,54);panelText(hud.protection,w-ax-aw-16,54)
  box(hud.firstMinute,8,62,math.min(340,w*.43),78)
 end
 box(hud.guideTitle,12,6,hud.firstMinute.Size.X.Offset-24,18);text(hud.guideTitle,11)
 box(hud.guideText,12,26,hud.firstMinute.Size.X.Offset-24,hud.firstMinute.Size.Y.Offset-30);text(hud.guideText,14)
 hud.banner.AnchorPoint=Vector2.new(.5,0);hud.banner.Position=UDim2.new(if portrait then .5 else .75,0,0,if portrait then 210 else 62);hud.banner.Size=UDim2.fromOffset(if portrait then w-16 else math.min(340,w*.43),54)
 hud.bannerText.Size=UDim2.new(1,-20,1,0);hud.bannerText.Position=UDim2.fromOffset(10,0);text(hud.bannerText,15)
 hud.destination.AnchorPoint=Vector2.new(.5,0);hud.destination.Position=UDim2.new(.5,0,0,if portrait then 272 else 146);hud.destination.Size=UDim2.fromOffset(math.min(w-16,500),62)
 hud.destinationText.Size=UDim2.new(1,-24,1,0);text(hud.destinationText,15)
 -- Leave the bottom corners for Roblox movement and jump controls.
 controls.bar.Size=UDim2.fromOffset(0,48);controls.bar.Position=UDim2.new(.5,0,1,if portrait then -146 elseif shortLandscape then -8 else -112)
 controls.shopButton.Text="SHOP";controls.targetButton.Text="SABOTAGE"
 controls.shopButton.Size=UDim2.fromOffset(math.min(158,if shortLandscape then w*.19 else (w-40)/2),48)
 controls.targetButton.Size=UDim2.fromOffset(math.min(174,if shortLandscape then w*.23 else (w-40)/2),48)
 text(controls.shopButton,16);text(controls.targetButton,16)
 controls.bar:FindFirstChildOfClass("UIListLayout").Padding=UDim.new(0,8)
 local hint=canvas:FindFirstChild("KeyHint");if hint then hint.Visible=not compact;hint.Position=UDim2.new(.5,0,1,-64);hint.TextSize=12 end
 -- Modal shop: one column on portrait, two/three columns on wide screens.
 local pw,ph=math.min(w-16,960),math.min(h-20,620)
 shop.panel.AnchorPoint=Vector2.new(.5,.5);shop.panel.Position=UDim2.fromScale(.5,.5);shop.panel.Size=UDim2.fromOffset(pw,ph);shop.panelScale.Scale=1
	 for _,o in shop.panel:GetChildren() do
	  if o:IsA("TextLabel") and o.Text=="SHOP" then box(o,16,12,120,30);text(o,24)
	  elseif o:IsA("TextLabel") and string.find(o.Text,"Spend Cash",1,true) then o.Visible=pw>=700 and not shortLandscape end
	  if o:IsA("TextButton") and o.Text=="X" then box(o,pw-58,10,44,44);text(o,20) end
	 end
	 box(shop.cashLabel,pw-202,6,130,22);text(shop.cashLabel,16)
	 box(shop.menaceLabel,pw-202,28,130,20);text(shop.menaceLabel,14)
	 for _,b in shop.tabButtons do b.Size=UDim2.fromOffset(math.min(160,(pw-52)/3),46);text(b,14) end
	 local tabs=shop.tabButtons.item.Parent;box(tabs,16,if shortLandscape then 52 else 80,pw-32,46)
	 local gridY=if shortLandscape then 104 else 140
	 box(shop.scroll,16,gridY,pw-32,math.max(64,ph-gridY-70))
	 local columns=if shortLandscape or pw<610 then 1 elseif pw<900 then 2 else 3
	 local cell=math.floor((pw-40-(columns-1)*12)/columns)
	 local grid=shop.scroll:FindFirstChildOfClass("UIGridLayout")
 local cardHeight=if shortLandscape then math.clamp(shop.scroll.Size.Y.Offset-4,96,122) else 204
 grid.CellSize=UDim2.fromOffset(cell,cardHeight)
 for _,r in shop.cards do
  if shortLandscape then
   box(r.button,cell-142,(cardHeight-52)/2,130,52)
   box(r.title,12,4,cell-170,20)
   box(r.description,12,26,cell-170,cardHeight-62)
   box(r.status,12,cardHeight-36,cell-170,32)
  else
   box(r.button,14,138,cell-28,52)
   box(r.title,14,10,cell-28,28)
   box(r.description,14,40,cell-28,52)
   box(r.status,14,94,cell-28,38)
  end
  text(r.button,if shortLandscape then 14 else 16)
  text(r.title,15);text(r.description,if shortLandscape then 13 else 15);text(r.status,12)
  box(r.firstBadge,math.max(100,cell-(if shortLandscape then 310 else 148)),10,134,18);text(r.firstBadge,10)
 end
 box(shop.footer,16,ph-60,pw-200,44);text(shop.footer,12);shop.footer.Visible=pw>=470
 shop.sourceNote.Visible=false
 box(shop.muteButton,pw-94,ph-58,78,46);text(shop.muteButton,13)
 box(shop.volumeButton,pw-180,ph-58,78,46);text(shop.volumeButton,13)
 -- Targeting keeps selectable rows, trick chips and confirmation at real touch size.
	 local tw,th=math.min(w-16,480),math.min(h-20,610)
	 targeting.panel.AnchorPoint=Vector2.new(.5,.5);targeting.panel.Position=UDim2.fromScale(.5,.5);targeting.panel.Size=UDim2.fromOffset(tw,th);targeting.panelScale.Scale=1
	 local targetH=if shortLandscape then 50 else math.clamp(th*.26,64,156)
	 box(targeting.targetScroll,12,if shortLandscape then 54 else 90,tw-24,targetH)
	 local trickY=if shortLandscape then 88 else 98+targetH
	 box(targeting.itemScroll,12,trickY+22,tw-24,if shortLandscape then math.max(44,th-186) else math.max(56,th-trickY-134))
 box(targeting.status,12,if shortLandscape then th-76 else th-108,tw-24,if shortLandscape then 16 else 36);text(targeting.status,if shortLandscape then 11 else 13)
 box(targeting.confirm,12,if shortLandscape then th-58 else th-64,tw-24,if shortLandscape then 46 else 52);text(targeting.confirm,14)
 for _,o in targeting.panel:GetChildren() do
  if o:IsA("TextButton") and o.Text=="X" then box(o,tw-56,10,44,44);text(o,20)
  elseif o:IsA("TextLabel") and o.Text=="SABOTAGE" then box(o,12,12,tw-80,30);text(o,23)
  elseif o:IsA("TextLabel") and o.Text=="TRICK" then o.Visible=not shortLandscape;box(o,12,trickY,tw-24,18);text(o,11)
  elseif o:IsA("TextLabel") and string.find(o.Text,"Pick a neighbour",1,true) then o.Visible=not shortLandscape;box(o,12,50,tw-24,32);text(o,13) end
 end
 local chipGrid=targeting.itemScroll:FindFirstChildOfClass("UIGridLayout")
 if shortLandscape then
  chipGrid.CellSize=UDim2.fromOffset(math.floor((tw-56)/3),math.clamp(math.floor((th-194)/2),44,60))
 else
  chipGrid.CellSize=UDim2.fromOffset(math.floor((tw-48)/2),60)
 end
 for _,chip in targeting.chips do chip.name.Position=UDim2.fromOffset(5,2);chip.name.Size=UDim2.new(1,-10,0,22);text(chip.name,12);chip.count.Position=UDim2.fromOffset(5,23);chip.count.Size=UDim2.new(1,-10,0,18);text(chip.count,12) end
 for _,row in targeting.rows do row.button.Size=UDim2.new(1,-8,0,targetH<64 and 48 or 64);row.name.Position=UDim2.fromOffset(10,2);row.detail.Position=UDim2.fromOffset(10,24);row.name.Size=UDim2.new(1,-100,0,24);text(row.name,14);row.detail.Size=UDim2.new(1,-100,0,20);text(row.detail,12);row.state.Position=UDim2.new(1,-90,0,0);row.state.Size=UDim2.new(0,80,1,0);text(row.state,11) end
 -- Notices are independent overlays, not shrunken desktop ribbons.
 notices.feedFrame.Size=UDim2.fromOffset(math.min(360,w-24),0);notices.feedFrame.Position=UDim2.new(1,-12,0,if portrait then 273 else 155)
 notices.alertFrame.Size=UDim2.fromOffset(math.min(640,w-24),90);notices.alertText.Size=UDim2.new(1,-32,1,0);notices.alertText.Position=UDim2.fromOffset(16,0);text(notices.alertText,15)
 notices.toastFrame.Size=UDim2.fromOffset(math.min(620,w-24),64);notices.toastText.Size=UDim2.new(1,-24,1,0);notices.toastText.Position=UDim2.fromOffset(12,0);text(notices.toastText,14)
 hud.root.ZIndex=2;controls.bar.ZIndex=5;shop.root.ZIndex=20;targeting.root.ZIndex=20
	 notices.feedFrame.ZIndex=35;notices.alertFrame.ZIndex=36;notices.toastFrame.ZIndex=37
	 local modal=shop.isOpen or targeting.isOpen or controls.house.root.Visible
	 controls.bar.Visible=not modal;hud.root.Visible=not modal
	 notices.feedFrame.Visible=not modal and not notices.alertFrame.Visible
end
return Responsive
