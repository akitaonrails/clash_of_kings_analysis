
local CakeView = class("CakeView", function()
	return cc.Layer:create()
end)

local NaiYou_Red = 1
local NaiYou_Green = 2
local NaiYou_Yellow = 3
local NaiYou_All = 4

-- 奶油红色  ItemSpec  213855
-- 奶油黄色  ItemSpec  213856
-- 奶油绿色  ItemSpec  213857
local NaiYouToolId_Red = 213855
local NaiYouToolId_Green = 213856
local NaiYouToolId_Yellow = 213857

function CakeView:create(parent)
	local view = CakeView.new()
	Drequire("game.activity.FourthAnniversary.Cake.CakeView_ui"):create(view, 0)
	if view:initView(parent) then
		return view
	end
end

function CakeView:initView(parent)
	CCLoadSprite:call("loadDynamicResourceByName", "FourthAnniversary_face")
	self.CakeController = require("game.activity.FourthAnniversary.Cake.CakeController").getInstance()
	self.m_parent = parent
    local cakePic = CCLoadSprite:call("createScale9Sprite", "BG_4year_cake.png")
	if cakePic then 
    	cakePic:setAnchorPoint(cc.p(0.5, 1))
    	self.ui.m_nodeCakePic:addChild(cakePic)
	end

	-- 110207=捐献奶油，制作蛋糕！蛋糕完成度越高奖励越好哟！
	self.ui.m_tipsLbl:setString(getLang("110207")) 
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDonateRed, getLang("115801")) --115801=捐献
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDonateGreen, getLang("115801"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDonateYellow, getLang("115801"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_donateAllBtn, getLang("110209")) --110209=全部捐献
	return true
end

function CakeView:onNaiYouNumSelectFinished(dict)
	if not dict then 
		return
	end
	local tblData = dictToLuaTable(dict)
	local tblDonate = {}
	tblDonate[1] = {itemId = tblData.itemId, itemNum = tonumber(tblData.num)}
	self.CakeController:donateNaiYou(tblDonate)
	self:showDonateAni(self.curDonateNaiYouIndex)
end

function CakeView:onCakeDataBack()
	self:updateView()
end

function CakeView:onNaiYouDonationBack()
	self:updateView()
end

function CakeView:onCakeDataBack()
	self:updateView()
end

function CakeView:onEnter()
    registerScriptObserver(self, self.onNaiYouNumSelectFinished, "Msg.NaiYouNumSelect.Finished")
    registerScriptObserver(self, self.onCakeDataBack, "Msg.Cake.Data.Back")
    registerScriptObserver(self, self.onNaiYouDonationBack, "Msg.NaiYou.Donation.Back") 
 	self.CakeController:reqCakeData()
end

function CakeView:onExit()
    unregisterScriptObserver(self, "Msg.NaiYouNumSelect.Finished")
    unregisterScriptObserver(self, "Msg.Cake.Data.Back")
    unregisterScriptObserver(self, "Msg.NaiYou.Donation.Back")
end

function CakeView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function CakeView:onTouchEnded(x, y)
	
end

local function getItemCount( itemId )
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	MyPrint("tinfo ", itemId, tinfo)
	if nil == tinfo then
		return 0
	end
	MyPrint("tinfo cnt", itemId, tinfo:call("getCNT"))
	return tinfo:call("getCNT")
end

function CakeView:showDonateAni(naiYouIndex)
	local tblItemIds = {NaiYouToolId_Red, NaiYouToolId_Green, NaiYouToolId_Yellow}
	local tblPostions = {}
	tblPostions[NaiYou_Red] = {-150, -400}
	tblPostions[NaiYou_Green] = {0, -400}
	tblPostions[NaiYou_Yellow] = {150, -400}
	local itemId = tblItemIds[naiYouIndex]
	if not itemId then 
		return
	end

	local toX = self.ui.m_nodeCakePic:getPositionX() + 10
	local toY = self.ui.m_nodeCakePic:getPositionY() - 100
    local angle = 0
	local beziercofig = {}
	beziercofig[1] = cc.p(toX,toY)
    beziercofig[2] = cc.p(toX,toY)
    local useTime = 0.5
    beziercofig[3] = cc.p(toX, toY)
    local forward = cc.BezierTo:create(useTime, beziercofig)
    forward = tolua.cast(forward, "cc.ActionInterval")
    local s1 = cc.Sequence:create(forward ,cc.DelayTime:create(0.01))
    local s2 = cc.Sequence:create(cc.RotateTo:create(useTime*0.7, angle))
    local spawn = cc.Spawn:create(s1,s2)
    local aniNode = CCNode:create()
    self:addChild(aniNode)
    aniNode:setPosition(tblPostions[naiYouIndex][1],tblPostions[naiYouIndex][2])
	iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(itemId), "icon") .. ".png"
    local iconSpr = CCLoadSprite:call("createSprite", iconName)
    aniNode:addChild(iconSpr)
    local action = cc.Sequence:create(spawn, cc.Hide:create())
    aniNode:runAction(action)
end

function CakeView:donate(naiYouIndex)
	-- self:showDonateAni(naiYouIndex)
	local function showItemGetView( itemId )
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
	end 

	local redCount = getItemCount(NaiYouToolId_Red)
	local greenCount = getItemCount(NaiYouToolId_Green)
	local yellowCount = getItemCount(NaiYouToolId_Yellow)
	local totalCount = redCount + greenCount + yellowCount
	local itemCount = 0
	local itemId = 0
	if naiYouIndex == NaiYou_Red then 
		itemCount = redCount
		itemId = NaiYouToolId_Red
	elseif naiYouIndex == NaiYou_Green then 
		itemCount = greenCount
		itemId = NaiYouToolId_Green
	elseif naiYouIndex == NaiYou_Yellow then
		itemCount = yellowCount
		itemId = NaiYouToolId_Yellow
	else
		if totalCount < 1 then 
			showItemGetView(NaiYouToolId_Red)
			return
		end
		local tblData = {}
		if redCount > 0 then 
			tblData[#tblData+1] = {itemId = tostring(NaiYouToolId_Red), itemNum=redCount}
			self:showDonateAni(NaiYou_Red)
		end
		if greenCount > 0 then 
			tblData[#tblData+1] = {itemId = tostring(NaiYouToolId_Green), itemNum=greenCount}
			self:showDonateAni(NaiYou_Green)
		end
		if yellowCount > 0 then 
			tblData[#tblData+1] = {itemId = tostring(NaiYouToolId_Yellow), itemNum=yellowCount}
			self:showDonateAni(NaiYou_Yellow)
		end
		self.CakeController:donateNaiYou(tblData)
		return 
	end

	if itemCount < 1 then 
		showItemGetView(itemId)
		return
	elseif itemCount == 1 then 
		local tblData = {}
		tblData[1] = {itemId=itemId, itemNum=itemCount}
		self.CakeController:donateNaiYou(tblData)
		self:showDonateAni(naiYouIndex)
		return
	end

	local dict = CCDictionary:create()
	dict:setObject(CCString:create("ToolNumSelectView"), "name")
	dict:setObject(CCString:create(tostring(itemId)), "itemId")
	dict:setObject(CCString:create("31"), "opFrom")
	dict:setObject(CCString:create(""), "targetId")
	LuaController:call("openPopViewInLua", dict)
	self.curDonateNaiYouIndex = naiYouIndex
end

function CakeView:updateView()
	NaiYouToolId_Red = self.CakeController.redNaiYouId 
	NaiYouToolId_Green = self.CakeController.greenNaiYouId
	NaiYouToolId_Yellow = self.CakeController.yellowNaiYouId
	-- MyPrint(NaiYouToolId_Red, NaiYouToolId_Green, NaiYouToolId_Yellow)

    local data = self.CakeController:getCakeProViewData()
    -- dump(data,"data1+++")
    self.ui.m_nodeProgress:removeAllChildren()
    if data and #data > 0 then 
    	local view = Drequire("game.activity.FourthAnniversary.Cake.CakeProView").create(data)
	    if view then
	        self.ui.m_nodeProgress:addChild(view)
	    end
	end
    local redCount = getItemCount(NaiYouToolId_Red)
	local greenCount = getItemCount(NaiYouToolId_Green)
	local yellowCount = getItemCount(NaiYouToolId_Yellow)
	local totalCount = redCount + greenCount + yellowCount

	local btnTxt = redCount > 0 and getLang("115801") or getLang("152740")
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDonateRed, btnTxt) --115801=捐献 152740=前往获取
	
	btnTxt = greenCount > 0 and getLang("115801") or getLang("152740")
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDonateGreen, btnTxt)

	btnTxt = yellowCount > 0 and getLang("115801") or getLang("152740")
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDonateYellow, btnTxt)
	
	self.ui.m_donateAllBtn:setEnabled(totalCount > 0)

	if self.itemPicCreated then 
		self.ui.m_iconNumLabel1:setString(redCount)
		self.ui.m_iconNumLabel2:setString(greenCount)
		self.ui.m_iconNumLabel3:setString(yellowCount)
	else
		local tbl = {itemId = tostring(NaiYouToolId_Red), type = 0, num = redCount}
	    self.ui.m_iconSpNode1:removeAllChildren()
	    LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_iconSpNode1, 80, nil, self.ui.m_iconNumLabel1,nil,true)
	    
	    self.ui.m_iconSpNode2:removeAllChildren()
	    tbl = {itemId = tostring(NaiYouToolId_Green), type = 0, num = greenCount}
	    LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_iconSpNode2, 80, nil, self.ui.m_iconNumLabel2,nil,true)
	    
	    self.ui.m_iconSpNode3:removeAllChildren()
	    tbl = {itemId = tostring(NaiYouToolId_Yellow), type = 0, num = yellowCount}
	    LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_iconSpNode3, 80, nil, self.ui.m_iconNumLabel3,nil,true)
   	 	self.itemPicCreated = true
	end
end

function CakeView:onDonateRedClick()
	self:donate(NaiYou_Red)
end

function CakeView:onDonateGreenClick()
	self:donate(NaiYou_Green)
end

function CakeView:onDonateYellowClick()
	self:donate(NaiYou_Yellow)
end

function CakeView:onClickDonateAll()
	self:donate(NaiYou_All)
end

return CakeView





