local MixedLayoutDesCtl = class('MixedLayoutDesCtl')
local instance = nil

function MixedLayoutDesCtl:getInstance()
    if not instance then
        instance = MixedLayoutDesCtl.new()
        instance:init()
    end
    return instance
end

function MixedLayoutDesCtl:purge()
    instance = nil
   
end

function MixedLayoutDesCtl:ctor()
    
end


function MixedLayoutDesCtl:init()
    self.mixedData = {}
end
function MixedLayoutDesCtl:getMixeMainConfig()
    if  self.mixed_description_main  then 
       return  self.mixed_description_main  

    end 

    self.mixed_description_main = {}
    local subCfg = luaXmlController:getGroupByKey("luaxml_mixed_description_main") or {}
    for k,v in pairs(subCfg) do
        self.mixed_description_main[v.id] = v
    end

    return self.mixed_description_main
end


function MixedLayoutDesCtl:getMixeSunConfig()
    if  self.mixed_description_sub  then 
       return  self.mixed_description_sub  

    end 

    self.mixed_description_sub = {}
    local subCfg = luaXmlController:getGroupByKey("luaxml_mixed_description_sub") or {}
    for k,v in pairs(subCfg) do
        self.mixed_description_sub[v.id] = v
    end

    return self.mixed_description_sub
end


function MixedLayoutDesCtl:createTitle(data,viewSize)
	-- body
	local node = cc.Node:create()
    
    local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 26, cc.size(0,0))
 
    itemNumLabel:setAnchorPoint(0.5, 0.5)
	
	local layer = cc.LayerColor:create(cc.c3b(36, 36, 37), viewSize.width, 40)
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
    pic:setOpacity(178)
    node:addChild(pic)

    node:addChild(itemNumLabel)
    itemNumLabel:setPosition(cc.p(0,20))

    return node,40
 
end
--data ={2,rewardID,rewardID}
function MixedLayoutDesCtl:createReward(data)
	 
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
function MixedLayoutDesCtl:createAvatar( data,viewSize)
	-- body
	if next(data) ~= nil and #data > 2 then

	   local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(data[2])
	   avatarShow:setScale(tonumber(data[3]))
	    --avatarShow:setScale(1)
	   return avatarShow,270
	end

end
function MixedLayoutDesCtl:createText(data,viewSize)

    local node = cc.Node:create()
    local height = 0

    local itemNumLabel = cc.Label:createWithSystemFont(getLang(data[2]), "Helvetica", 18, cc.size(viewSize.width-20,0))
    itemNumLabel:setAnchorPoint(0, 0)
    itemNumLabel:setColor(cc.c3b(108,108,108))
    node:addChild(itemNumLabel,1)
    itemNumLabel:setPosition(cc.p(-viewSize.width/2 +10,20))
    height =  itemNumLabel:getContentSize().height + 20

    local layerBg = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xingxi-toumingdu45%.png")
    layerBg:setAnchorPoint(cc.p(0, 0))
    layerBg:setOpacity(115)
    layerBg:ignoreAnchorPointForPosition(false)
    layerBg:setPreferredSize(cc.size(viewSize.width,height + 20))
    layerBg:setPosition(cc.p(-(viewSize.width)/2, 0))
    node:addChild(layerBg,0)
    
    height = height + 30
    return node,height

end 
function MixedLayoutDesCtl:createPicetureText(data,viewSize)
    if next(data) ~= nil and #data > 2 then
    		
        local node = cc.Node:create()
        local height = 0

        local itemNumLabel = cc.Label:createWithSystemFont(getLang(data[2]), "Helvetica", 18, cc.size(viewSize.width-20,0))
        itemNumLabel:setAnchorPoint(0, 0)
        itemNumLabel:setColor(cc.c3b(108,108,108))
        node:addChild(itemNumLabel,1)
        itemNumLabel:setPosition(cc.p(-viewSize.width/2 +10,20))
        height = itemNumLabel:getContentSize().height + 20

        local pic = CCLoadSprite:call("createSprite",data[3])
        pic:setAnchorPoint(0.5, 0)
      --  pic:setPositionY(-10)
        pic:setPosition(cc.p(0,height +10))
        node:addChild(pic,1)
        height = height + pic:getContentSize().height + 10
        local width =  pic:getContentSize().width 
        
         if width > 500 then 
            local scale = 500/width
            pic:setScale(scale)
            height = height * scale
         end 
	     
        local layerBg = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xingxi-toumingdu45%.png")
        layerBg:setAnchorPoint(cc.p(0, 0))
        layerBg:setOpacity(115)
        layerBg:ignoreAnchorPointForPosition(false)
        layerBg:setPreferredSize(cc.size(viewSize.width,height))
        layerBg:setPosition(cc.p(-(viewSize.width)/2, 0))
        node:addChild(layerBg,0)
        
        height = height + 10
        return node,height
   end
end 
---data = {3,描述文字，图片}
function MixedLayoutDesCtl:createTextPiceture(data,viewSize)
    if next(data) ~= nil and #data > 2 then
    		
        local node = cc.Node:create()
        local height = 0
        local pic = CCLoadSprite:call("createSprite",data[3])
        pic:setAnchorPoint(0.5, 0)
      --  pic:setPositionY(-10)
        node:addChild(pic,1)
        height = pic:getContentSize().height + 10
        local width =  pic:getContentSize().width 
        
         if width > 500 then 
            local scale = 500/width
            pic:setScale(scale)
            height = height * scale
         end 
	    local itemNumLabel = cc.Label:createWithSystemFont(getLang(data[2]), "Helvetica", 18, cc.size(viewSize.width-20,0))
        itemNumLabel:setAnchorPoint(0, 0)
        itemNumLabel:setColor(cc.c3b(108,108,108))
        node:addChild(itemNumLabel,1)
        itemNumLabel:setPosition(cc.p(-viewSize.width/2 +10,height))
        height = height + itemNumLabel:getContentSize().height + 10


         local layerBg = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xingxi-toumingdu45%.png")
        layerBg:setAnchorPoint(cc.p(0, 0))
        layerBg:setOpacity(115)
        layerBg:ignoreAnchorPointForPosition(false)
        layerBg:setPreferredSize(cc.size(viewSize.width,height))
        layerBg:setPosition(cc.p(-(viewSize.width)/2, 0))
        --layerBg:setPosition(cc.p(0.5, height))
        node:addChild(layerBg,0)
        
        height = height + 10

        return node,height
   end

end



function MixedLayoutDesCtl:getMixeViewByMixId(mixId,viewSize)
    local data = self:getMixeData(mixId)
     
    local  posY = 0
    for _,v in pairs(data.res) do
         CCLoadSprite:call("loadDynamicResourceByName",v)
    end 
    local item = cc.Node:create()
	for i,v in ipairs(data.content) do
		if v.title or v.subTitle then
			local node,height = self:createTitle(v,viewSize)
			item:addChild(node)
			posY = posY +height
			node:setPosition(cc.p(0,-posY- 10))
		elseif 	v.data then
			local type = tonumber(v.data[1])
			--type 1 皮肤 2 奖励 3 图片文字
			 local node,height 
			if type ==  1 then
                node,height = self:createAvatar(v.data,viewSize)
			elseif type ==  2 then
				 node,height = self:createReward(v.data,viewSize)
			elseif type == 3 then
				 node,height = self:createTextPiceture(v.data,viewSize)
            elseif type == 4 then
				 node,height = self:createPicetureText(v.data,viewSize)
            elseif type == 5 then
				 node,height = self:createText(v.data,viewSize)
            end
            if node then
               
            	item:addChild(node)
			    posY = posY + height
			    node:setPosition(cc.p(0,-posY))
                 if v.index and v.index ~= ""  then
                   node:setName(v.index)
                   node.realHeight = height
                end
            end
			
		end
	end

    return item,posY
end 
function MixedLayoutDesCtl:getMixeData(mixId)
    -- if self.mixedData[mixId] then
    --     return self.mixedData[mixId]
    -- end

    local  mainData =  self:getMixeMainConfig()[mixId]
    
    local data = {}
     
    data.tittle = mainData.tittle
    data.res =  string.split(mainData.res, "|")
    data.content ={}
    local arr = string.split(mainData.sudid, "|")
    
    for _,v in ipairs(arr) do

        local subData = self:getMixeSunConfig()[v]
        if subData then
            if subData.title and subData.title ~= ""  then
                table.insert( data.content,{title = getLang(subData.title)})
            end
            if subData.content ~= "" then
                table.insert(data.content,{data = string.split(subData.content,","),index = subData.index }) 
            end
           
        end
    end

     self.mixedData[mixId] = data

     return data
end 

function MixedLayoutDesCtl:getMixeViewTittle(mixId)
    local data = self:getMixeData(mixId)
    return data.tittle
end 
return MixedLayoutDesCtl
