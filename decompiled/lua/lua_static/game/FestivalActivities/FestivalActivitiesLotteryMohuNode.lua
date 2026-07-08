------------------
---抽奖 魔壶活动
-------------------
local FestivalActivitiesLotteryMohuNode = class("FestivalActivitiesLotteryMohuNode", Drequire("game.FestivalActivities.FestivalActivitiesLotteryNode"))

function FestivalActivitiesLotteryMohuNode:create(actId)
	local dynamicRes = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  actId, "dynamicRes")
    local res = dynamicRes ~= "" and dynamicRes or "lotteryRandomPao_face"
	CCLoadSprite:call("loadDynamicResourceByName", res)
	local node = FestivalActivitiesLotteryMohuNode.new(actId,"game.FestivalActivities.FestivalActivitiesLotteryMohuNode_ui")
	self.actId = actId
	if node:initNode() then return node end
end

--特殊特效动画在这里添加
function FestivalActivitiesLotteryMohuNode:initNode( ... )	
	--添加界面效果以及动画
	local size = self.ui.m_aniNode:getContentSize()
	local clipNode = CCClipNode:call("create", size.width, size.height)
	clipNode  = tolua.cast(clipNode , "cc.Node")
	self.ui.m_aniNode:addChild(clipNode)
	
	local para6 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para6")
	--local para6 = "sk_lotteryMohu.atlas|lotteryMohu.json|loop;smoke|10,140"
	--local para6 = "sk_lotteryRandomPao.atlas|lotteryRandomPao.json|1static;2kaipao|290,140"
	local aniStr = string.split(para6,"|")
	if #aniStr > 2 then
		
		self.animation = self:createAnimation(aniStr[1],aniStr[2])
		if self.animation then
			local aniName = string.split(aniStr[3],";")
			self.aniName = aniName
			
			if #aniName >= 1 then
				self.animation:setAnimation(0, aniName[1], true)
			end 
			local pos = string.split(aniStr[4],",")
			if #pos > 1 then
				self.animation:setPosition(cc.p(tonumber(pos[1]),tonumber(pos[2])))
			end
			clipNode:addChild(self.animation)		

			 local function animationCallBack( event )
             
             	if   event ~= nil and  event.animation == aniName[2] then
             	 	 if event.type == "event" then 
             	 	 	local data = self.lotteryCtl:getData(self.actId)
						local cardNum = table.getn(data.randomReward or { })	
						local item = data.randomReward[cardNum]
						local itemNode =  self:createItemAction({itemId = item.value.id, num =item.value.num})
						self.ui.m_nodeItem:removeAllChildren()
					    self.ui.m_nodeItem:addChild(itemNode) 
					elseif event.type == "complete" then
		                 self:updateUI()			
						 self.clickedRandom = 0
					     self.animation:setAnimation(0, aniName[1], true)
					     self.ui.m_nodeItem:removeAllChildren()
            	    end   

			    end
               
             end
             self.animation:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_EVENT) 
			 self.animation:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
		end
	end


	return true
end

--切页显示回调
function FestivalActivitiesLotteryMohuNode:showFunc()
	if self.animation and self.aniName then
		self.animation:setAnimation(0, self.aniName[1], false)
	end
end

function FestivalActivitiesLotteryMohuNode:playAniBegan( )
	--点击糖果包	
	if self.animation and self.aniName then
		self.animation:setAnimation(0, self.aniName[2], false)
	end
end
function FestivalActivitiesLotteryMohuNode:playcardAction()
	
end

function FestivalActivitiesLotteryMohuNode:createItemAction( itemData )
	-- body
	local node = cc.Node:create()
	local function createItem(  )
		-- body
		local iconSize = 50
		local info = ToolController:call("getToolInfoByIdForLua",tonumber(itemData.itemId))
		local pic =  CCCommonUtilsForLua:call("getPropById", itemData.itemId, "icon") .. ".png"
     
        local color = CCCommonUtilsForLua:call("getPropById", itemData.itemId, "color")
		local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", tonumber(color)))
		CCCommonUtilsForLua:setSpriteMaxSize(iconBg, iconSize, true)
		iconBg:setOpacity(0)
		iconBg:setTag(1)
		node:addChild(iconBg)
		local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
		icon:setOpacity(0)
		CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize-4, true)
		 node:addChild(icon)
		 icon:setTag(2)

		local itemNumLabel = cc.Label:createWithSystemFont(itemData.num, "Helvetica", 18, cc.size(0.0,0))
		node:addChild(itemNumLabel)
        itemNumLabel:setAnchorPoint(1, 0.5)
        itemNumLabel:setPosition(cc.p(iconSize/2,- iconSize/2 +15))
        itemNumLabel:setTag(3)
        itemNumLabel:setOpacity(0)
	
	end

	createItem()

     local num = node:getChildrenCount()
     for i=1,num do
    	local  item = node:getChildByTag(i)
        if item then
        	item:runAction(cc.Sequence:create(cc.FadeIn:create(1)))
        end

    end
    --创建粒子
	local params = {}
    params.tblParticles ={"zhai_huoxing.plist"}
    params.tblPositions = {cc.p(88,-89)}
    params.isCreateNewParNode = true
    params.scale = 1
    node:addChild(createParticlesNode(params))

    return node
end
function FestivalActivitiesLotteryMohuNode:createAnimation( fileName,jsonName)
	--添加界面效果以及动画
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. jsonName
	local atlas = rootPath .. fileName
	
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then			
			return animationObj
		end
	end
	return nil
end
function FestivalActivitiesLotteryMohuNode:addBtnPaticle()
end


return FestivalActivitiesLotteryMohuNode