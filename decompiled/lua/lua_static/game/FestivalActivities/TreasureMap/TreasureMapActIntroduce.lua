--- 夜市教学面板
local TreasureMapActIntroduce = class("TreasureMapActIntroduce", function( )
	  return PopupBaseView:create()
end)

function TreasureMapActIntroduce:ctor(xmlName)

 
end

function TreasureMapActIntroduce:create(xmlName,resParams)
	local view = TreasureMapActIntroduce.new(xmlName)

    if resParams then 
        
        for _ ,v in pairs(resParams) do 
            CCLoadSprite:call("loadDynamicResourceByName",v)
        end 
        
    end 
	Drequire("game.FestivalActivities.TreasureMap.TreasureMapActIntroduce_ui"):create(view, 0)
  
	if view:initNode(xmlName) then return view end
end

function TreasureMapActIntroduce:initNode(xmlName)
    registerTouchHandler(self)
     self.data = {}
     --解析数据
    local k1 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", xmlName, "k1") or ""
 --    k1 = "k2|k3"
	-- k2 = "151774|151774;1,CityBalloon_face,0.1|151774;2,252812,252813"
	-- k3 = "151774|151774;3,151774,introduce1.png|151774;3,151774,introduce2.png|151774;3,151774,introduce3.png|151774;3,151774,introduce4.png"
	self.ui.m_lbTitle:setString(getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", xmlName, "k4")))
    
    local  data = string.split(k1,"|")
   
    if next(data) == nil then return false end
    for i,v in ipairs(data) do
         local k = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", xmlName, v) or ""
      
        local kData = string.split(k,"|")
        
        if next(kData) > 0 then
        	for j,data in ipairs(kData) do
        		local item = string.split(data,";")
        		if #item == 1  then
        	         table.insert( self.data,{title = getLang(item[1])})
        	     elseif  #item > 1 then
        	     	  table.insert( self.data,{subTitle = getLang(item[1])})
        	       	  table.insert( self.data,{data = string.split(item[2],",") })


        	     end
            end 
        	
        end

    end
    --dump(self.data,"data---111--") 
      
   ----创建scrollview

   local  scrollView = cc.ScrollView:create()
   local viewSize = self.ui.m_nodeScroll:getContentSize()
	self.viewSize = viewSize
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scrollView:setClippingToBounds(true)
    scrollView:setBounceable(false)
    scrollView:setTouchEnabled(true)
    self.scrollView = scrollView
    self.ui.m_nodeScroll:addChild(scrollView)

    self:refreshUI()
    
	
	return true
end


function TreasureMapActIntroduce:onTouchBegan( x,y )
	if not touchInside(self.ui.m_touchNode, x, y) then
		return true
	end
	return false
end


function TreasureMapActIntroduce:onTouchEnded( x,y )
	if not touchInside(self.ui.m_touchNode, x, y) then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		PopupViewController:call("removePopupView", self)
	end
end

function TreasureMapActIntroduce:onClickOKBtn( ... )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removePopupView", self)
end
function TreasureMapActIntroduce:refreshUI()
	
	if next(self.data) == nil then return end
     if self.layer then
     	self.layer:removeFromParent()
     end
	local  posY = 0
	local item = cc.Node:create()
	for i,v in ipairs(self.data) do
		if v.title or v.subTitle then
			local node,height = self:createTitle(v)
			item:addChild(node)
			posY = posY +height
			node:setPosition(cc.p(0,-posY))
		elseif 	v.data then
			local type = tonumber(v.data[1])
			--type 1 皮肤 2 奖励 3 图片文字
			 local node,height 
			if type ==  1 then
                node,height = self:createAvatar(v.data)
			elseif type ==  2 then
				 node,height = self:createReward(v.data)
			elseif type == 3 then
				 node,height = self:createTextPiceture(v.data)
            end
            if node then
            	item:addChild(node)
			    posY = posY + height
			    node:setPosition(cc.p(0,-posY))
            end
			
		end
	end
	local bg = cc.LayerColor:create(cc.c3b(0, 0, 0), self.viewSize.width, posY)
    bg:ignoreAnchorPointForPosition(false)
	bg:setAnchorPoint(cc.p(0,0))

   self.layer = cc.Layer:create()
   self.layer:addChild(bg)
   self.layer:addChild(item)
   self.layer:setContentSize(self.viewSize.width,posY)
   item:setPosition(cc.p(self.viewSize.width/2,posY))
   self.scrollView:addChild(  self.layer)
   self.scrollView:setContentSize(  self.layer:getContentSize())
   self.scrollView:setContentOffset(cc.p(0, self.viewSize.height -   self.layer:getContentSize().height))

end
-- data = {title} 或者 {subtitle}
function TreasureMapActIntroduce:createTitle( data )
	-- body
	local node = cc.Node:create()
    
    local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 26, cc.size(0,0))
 
    itemNumLabel:setAnchorPoint(0.5, 0.5)
	
	local layer = cc.LayerColor:create(cc.c3b(36, 36, 37), self.viewSize.width, 40)
    layer:ignoreAnchorPointForPosition(false)
    layer:setAnchorPoint(cc.p(0.5,0))
    node:addChild(layer)
 
    if data.title then
        itemNumLabel:setColor(cc.c4b(106,170,227))
        itemNumLabel:setString(data.title)
        itemNumLabel:setSystemFontSize(23)
    elseif data.subTitle then
        
        itemNumLabel:setColor(cc.c3b(147,147,147))
        itemNumLabel:setString(data.subTitle)
        itemNumLabel:setSystemFontSize(20)
    end
    local picName = data.title and "title_bg.png" or "subtitle_bg.png"
    local pic = CCLoadSprite:call("createSprite",picName)
    pic:setAnchorPoint(cc.p(0.5,0))
    pic:setScaleX(3.6)
    node:addChild(pic)

    node:addChild(itemNumLabel)
    itemNumLabel:setPosition(cc.p(0,20))

    return node,40
 
end
--data ={2,rewardID,rewardID}
function TreasureMapActIntroduce:createReward(data)
	 
	 local rewardIds = {}
	for i,v in ipairs(data) do
		if i ~= 1 then
			table.insert(rewardIds,v)
		end
	end
	 if next(rewardIds)== nil then return end
	
     local allData = {}
     local list = {}
	 for i,v in ipairs(rewardIds) do
	 	local rwdData = GlobalData:call("getCachedRewardData", v)
        rwdData = arrayToLuaTable(rwdData) 
         if rwdData and #rwdData > 0 then
             for j,reward in ipairs(rwdData) do
             	table.insert(allData,reward)
             end
         else
            table.insert(list,v)
         end 
      end

	  if next(list) ~= nil then
            GlobalData:call("shared"):call("requestMultiRewardData", list)
      end

      if next(allData) == nil then return end
     
      	  local itemSize = cc.size(90,90)
      	  local line = 5
          local node = cc.Node:create()
          local layerSize = cc.size(itemSize.width*line,itemSize.height*math.ceil(#allData/5))
          node:setContentSize(layerSize)
          node:setAnchorPoint(cc.p(0.5,0))
      	for i,v in ipairs(allData) do
     
	          local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell").create()
	          item:refreshCell(v)
            node:addChild(item)
            item:setAnchorPoint(cc.p(0,0))
            item:setPosition(cc.p((i-1)%line*itemSize.width,layerSize.height - math.floor((i-1)/line)*itemSize.height - itemSize.height))
      	end

      	  return node , node:getContentSize().height

end
--data ={2,avatar名字,大小}
function TreasureMapActIntroduce:createAvatar( data )
	-- body
	if next(data) ~= nil and #data > 2 then

	   local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(data[2])
	   avatarShow:setScale(tonumber(data[3]))
	    --avatarShow:setScale(1)
	   return avatarShow,270
	end

end
---data = {3,描述文字，图片}
function TreasureMapActIntroduce:createTextPiceture(data)
    if next(data) ~= nil and #data > 2 then
    		
        local node = cc.Node:create()
        local height = 0
        local pic = CCLoadSprite:call("createSprite",data[3])
        pic:setAnchorPoint(0.5, 0)
      --  pic:setPositionY(-10)
        node:addChild(pic)
        height = pic:getContentSize().height + 10
        local width =  pic:getContentSize().width 
        
         if width > 500 then 
            local scale = 500/width
            pic:setScale(scale)
            height = height * scale
         end 
	    local itemNumLabel = cc.Label:createWithSystemFont(getLang(data[2]), "Helvetica", 18, cc.size(self.viewSize.width-20,0))
        itemNumLabel:setAnchorPoint(0, 0)
        itemNumLabel:setColor(cc.c3b(108,108,108))
        node:addChild(itemNumLabel)
        itemNumLabel:setPosition(cc.p(-self.viewSize.width/2 +10,height))
        height = height + itemNumLabel:getContentSize().height + 10
        return node,height
   end

end


function TreasureMapActIntroduce:onEnter( ... )
	-- body	
	registerScriptObserver(self, self.refreshUI, 'MSG_GET_MULTY_REWARD_DETAIL_BACK')   
end
function TreasureMapActIntroduce:onExit( ... )
	-- body
	unregisterScriptObserver(self, 'MSG_GET_MULTY_REWARD_DETAIL_BACK')
end


return TreasureMapActIntroduce