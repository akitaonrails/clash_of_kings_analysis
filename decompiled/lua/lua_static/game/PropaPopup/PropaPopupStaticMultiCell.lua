-- @Author: tangwen
-- @Date:   2019-06-06 14:03:14
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-14 13:08:29
local PropaPopupStaticMultiCell = class("PropaPopupStaticMultiCell", cc.Layer)

function PropaPopupStaticMultiCell:ctor()
end
   

function PropaPopupStaticMultiCell:create()
    local view = PropaPopupStaticMultiCell.new()
    -- /Users/a0/cok/client/IF/Resources/lua_static/game/PropaPopup/PropaPopupStaticMultiCell.lua
    Drequire("game.PropaPopup.PropaPopupStaticMultiCell_ui"):create(view, 0)
    if view:initView() then return view end
end

function PropaPopupStaticMultiCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0, false)
end

function PropaPopupStaticMultiCell:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function PropaPopupStaticMultiCell:initView()
	self.m_tipTxt = utils.getExtendClass("adaptLabelTTF").create("initStr",
	cc.size(350,45),{cc.c3b(225,225,225),12})
	local tt = self.ui.m_msgLabel
	local tx,ty = tt:getPosition()
	local pa = tt:getParent()
	pa:addChild(self.m_tipTxt)
	self.m_tipTxt:setPosition(cc.p(tx,ty))
	self.tipTxtLineH = self.m_tipTxt:getTextHeight()	--14

	registerTouchHandler(self)
	self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function PropaPopupStaticMultiCell:refreshCell( info,idx )
	self.m_idx = idx
	self.m_info = info

	utils.dump(info,"PropaPopupStaticMultiCell:refreshCell")

	self.ui.m_tittle:setString(getLang(info.title))
	self.m_tipTxt:setString(getLang(info.content))
	self:adaptTipText()

	local sf,default = utils.getSafeSpriteFrame(info.pic .. ".png","worldBossMail.png")
	local bg = self.ui.m_bg
	bg:setSpriteFrame(sf)
	local bg_size = bg:getContentSize()
	local sx,sy = self:sizeAdaptToScale(bg_size,self.ui.m_rootNode:getContentSize())
	bg:setScaleX(sx)
	bg:setScaleY(sy)
end

--make size1 scale to put in size2
function PropaPopupStaticMultiCell:sizeAdaptToScale( size1,size2 )
	utils.dump(size1,"sizeAdaptToScale")
	utils.dump(size2,"sizeAdaptToScale")
    local sx = size2.width / size1.width
    local sy = size2.height / size1.height
    return sx,sy
end

function PropaPopupStaticMultiCell:onTouchBegan(x, y)
	-- cclog("PropaPopupStaticMultiCell:onTouchBegan")
    if isTouchInsideVis(self.ui.m_bg, x, y) then
    	-- cclog("onTouchBegan,,,")
        self.touchPoint = ccp(x, y)
        return true
    end
end

function PropaPopupStaticMultiCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    -- don't change this code order
    local goType,id,goParam = self.m_info.goType,self.m_info.id,self.m_info.goParam
    if id then
        LogController:postEventLog("PropaJumpLog", {id = id})
    end
	
	local baseView = PopupViewController:call("getCurrentPopupView")
	local tvp = baseView.ui.tvDict["m_contentTable"]
	local pData
	if tvp ~= nil then
		pData = tvp.dataSource 
	end

	PopupViewController:call("removeAllPopupView")
	
    if goType and goParam then
    	CCCommonUtilsForLua.jumpToTarget(atoi(goType), goParam)
	end
	
	local goView = PopupViewController:call("getCurrentPopupView")
	if goView and pData then
		local oldCleanFunc = goView.onCleanup or function ()end

		local newCleanFunc = handler(goView,function (  )
			oldCleanFunc(goView)

			local isAllShowed = true
			for k,v in ipairs(pData) do
				if(v.goParam == goParam) then v.isShowed = true end
				if(v.isShowed == false) then isAllShowed = false end
			end			
			
			if(isAllShowed == false) then
				Drequire("game.PropaPopup.PropaPopupController").getInstance():showPopup(pData)
			end			
		end)
		goView.onCleanup = newCleanFunc
	end
end

function PropaPopupStaticMultiCell:update(dt)
	local baseView = PopupViewController:call("getCurrentPopupView")
	if baseView then 
		local posScroll = self.m_tipTxt:getInnerScroll():convertToWorldSpace(cc.p(0,0))
		local scrollViewSize = self.m_tipTxt:getInitSize()
		local baseViewPos =  baseView.ui.m_contentTable:convertToWorldSpace(cc.p(0,0))
		local baseViewSize = baseView.ui.m_contentTable:getViewSize()
		local bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
		local scale = 1
		if bIsPad then scale = 2 end

		if posScroll.y > baseViewPos.y + baseViewSize.height * scale or posScroll.y < baseViewPos.y - scrollViewSize.height * scale then 
			if self.m_tipTxt:isVisible() == true then self.m_tipTxt:setVisible(false) end
		elseif self.m_tipTxt:isVisible() == false then 
			self.m_tipTxt:setVisible(true)
			self:adaptTipText()
		end
	end
end

function PropaPopupStaticMultiCell:adaptTipText()
	local innerTextH = self.m_tipTxt:getTextHeight()
	if innerTextH then
		self.ui.m_TextBg:setVisible(true)
		self.m_tipTxt:getInnerScroll():setBounceable(false)
		if innerTextH == 0 then
			self.ui.m_TextBg:setVisible(false)
			self.ui.m_ctrlBtn:setTouchEnabled(true)
			self.ui.m_ctrlBtn:setSwallowsTouches(false)
		elseif innerTextH == self.tipTxtLineH then
			self.ui.m_TextBg:setScaleY(1)
			self.ui.m_ctrlBtn:setTouchEnabled(true)
			self.ui.m_ctrlBtn:setSwallowsTouches(false)
		elseif innerTextH == self.tipTxtLineH*2 then
			self.ui.m_TextBg:setScaleY(1.5)
			self.ui.m_ctrlBtn:setTouchEnabled(true)
			self.ui.m_ctrlBtn:setSwallowsTouches(false)
		elseif innerTextH == self.tipTxtLineH*3 then
			self.ui.m_TextBg:setScaleY(2)
			self.ui.m_ctrlBtn:setTouchEnabled(true)
			self.ui.m_ctrlBtn:setSwallowsTouches(false)
		elseif innerTextH > self.tipTxtLineH*3 then
			self.ui.m_TextBg:setScaleY(2.5)
			self.m_tipTxt:getInnerScroll():setBounceable(true)
			if self.ui.m_ctrlBtn:isSwallowsTouches() == false then 
				self.ui.m_ctrlBtn:setTouchEnabled(true)
				self.ui.m_ctrlBtn:setSwallowsTouches(true)
			end
		end
	end
end

return PropaPopupStaticMultiCell