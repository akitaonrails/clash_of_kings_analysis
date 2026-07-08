local FestivalActCoinFountainNode = class("FestivalActCoinFountainNode", cc.Layer)



function FestivalActCoinFountainNode:ctor(actId, ccb_ui,viewSize)
    CCLoadSprite:call("loadDynamicResourceByName","CoinFountain_face")
	ccb_ui = ccb_ui or "game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainNode_ui"
	Drequire(ccb_ui):create(self, 0,viewSize)
	self.controller = require("game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainCtr").getInstance()
	self.actId = actId
    self.isCanWish = true
end

function FestivalActCoinFountainNode:create(actId, ccb_ui,viewSize)
	local node = FestivalActCoinFountainNode.new(actId, ccb_ui,viewSize)
	if node:initNode() then return node end

end

function FestivalActCoinFountainNode:initNode( )
	self.ui.m_node:setVisible(false)
	self.controller:reqData(self.actId)
    registerTouchHandler(self)
  	self:setTouchEnabled(true)
	self:setSwallowsTouches(true)
    local posStr = {"A","B","C","D","E","F","G","H","I"}
    for i=1,9 do
    	
    	self.ui["m_lbPos"..i]:setString(posStr[i])
	end
	self:setInfoByType()
	return true
end


function FestivalActCoinFountainNode:refreshUI( )
	self.ui.m_node:setVisible(true)
	for i=1,9 do
		if not self.ui["m_lbCount_"..i]  then 
			Dprint("")
		end 
    	self.ui["m_lbCount_"..i]:setString(self.controller.items[i].itemNum)
        if self.controller.items[i].itemNum < self.controller.items[i].itemNeedNum then
    		  CCCommonUtilsForLua:call("setSpriteGray", self.ui["m_spr_"..i], true)    		   
    	end
    end

    for i=1,9 do
    	if self.controller.items[i].itemNum < self.controller.items[i].itemNeedNum then
    		 	self.isCanWish = false
    		 	break   
    	end
    end

	-- 670561|670562|670567;1000000|670568
	if #self.controller.clientDialog > 1 then
		self.ui.m_btnLabel:setString(getLang(self.controller.clientDialog[1]))
		local goldStr = self.controller.clientDialog[3]
		local goldArr = string.split(goldStr, ";")
		self.ui.m_tips:setString(getLang(goldArr[1], goldArr[2]))
		if self.ui.m_nodeTitleGold then
			self:setTitleGold(self.controller.clientDialog[4])
		else
            self.ui.m_TitleGold:setString(getLang(self.controller.clientDialog[4], self.controller.leftCoin))
		end
	end

    -- self.ui.m_goldNum:setString(self.controller.leftCoin)
    self.ui.m_lbLeftWishCount:setString(getLang("650350",self.controller.leftWishCount))
	self.ui.m_wishBtn:setEnabled(true)
end
function FestivalActCoinFountainNode:setTitleGold(dialog)
	local leftNum = tonumber(self.controller.leftCoin)
	local textFomat1 = "<s 22><c ffffffff>"
	local textFomat2 = "<c 84e9aaff>"
	local text = textFomat1..getLang(dialog,textFomat2..leftNum..textFomat1)
	local tempLb = cc.Label:createWithSystemFont(getLang(dialog,leftNum), "Helvetica", 18)
	local width = tempLb:getContentSize().width
	width = width > 580 and 640 or width +60
	local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), true, false)
	self.ui.m_nodeTitleGold:removeAllChildren()
	self.ui.m_nodeTitleGold:addChild(contentLabel)
	
end
function FestivalActCoinFountainNode:setInfoByType()
	if self.controller.picType > 0 then -- 金币type=0 不换资源，其他的替换图片
		local piece_num = {"a", "b", "c", "d", "e", "f", "g", "h", "i"}
		for i=1, #piece_num do
			local sf = CCLoadSprite:call("getSF", "suipian_" .. piece_num[i] .. "_" .. self.controller.picType .. ".png") 
			if sf then
				self.ui["m_spr_" .. i]:setSpriteFrame(sf)
			end
		end

		CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_wishBtn, "BTN_4year_wish_" .. self.controller.picType .. ".png")
	end
end



function  FestivalActCoinFountainNode:onTouchBegan(x,y)
     if  touchInside(self.ui.m_node, x, y)  and self.ui.m_node:isVisible(true) then
     	 for i=1,self.controller.suipianCount do
			 if touchInside(self.ui["m_spr_"..i],x,y) then
			 	
			 	local itemID = self.controller.items[i].itemId
			 	    local view = Drequire("game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainItemHelp"):create(itemID)
					PopupViewController:call("addPopupView", view)

                 break
			 end
		end   
		return true
	 end
end

function FestivalActCoinFountainNode:onBtnWishClick(  )
    if self.controller.todayLeftWishCount <=0 then
         CCCommonUtilsForLua:call("flyHint", "", "", getLang("670557"))
        return
    end

    if self.controller.leftCoin <= 0 then
         CCCommonUtilsForLua:call("flyHint", "", "", getLang("110240"))
        return
    end

    if self.controller.leftWishCount <= 0 then
       CCCommonUtilsForLua:call("flyHint", "", "", getLang("622005"))
    	return
    end 


    if not self.isCanWish then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
        return
    end
     self.ui.m_wishBtn:setEnabled(false)
     self.controller:reqWish(self.actId)

end
function FestivalActCoinFountainNode:onClickDetailBtn()
	 local view = Drequire("game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainReward"):create(self.controller.rewardPoolArr)
     PopupViewController:call("addPopupView", view)
end
function FestivalActCoinFountainNode:updateTime(dt)
	if not self.endTime then 
		self.endTime = ActivityController.getInstance():getActRangeTime(self.actId) 
	end
	local leftTime = self.endTime -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(CC_SECTOA(leftTime))
	else
		self.ui.m_lbTime:setString(getLang("41576280"))
	end
end


function FestivalActCoinFountainNode:onEnter( )
	if self.ui.m_lbTime then
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			self:updateTime(dt)
				end, 1, false))
		  self:updateTime(0)
	end
    registerScriptObserver(self, self.refreshUI, "FestivalActCoinFountainNode_refresh")
end



function FestivalActCoinFountainNode:onExit( )
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
	 unregisterScriptObserver(self, "FestivalActCoinFountainNode_refresh")

end




return FestivalActCoinFountainNode