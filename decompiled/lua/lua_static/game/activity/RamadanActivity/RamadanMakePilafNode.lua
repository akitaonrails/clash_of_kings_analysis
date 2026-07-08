local RamadanMakePilafNode = class("RamadanMakePilafNode", cc.Node)

local default_ccb_ui = "game.activity.RamadanActivity.RamadanMakePilafNode_ui"

function RamadanMakePilafNode:ctor(actId, ccb_ui)
    -- dump(ccb_ui, "RamadanMakePilafNode:ctor+++")
    ccb_ui = ccb_ui or default_ccb_ui
    local obj = ActivityController:call("getInstance"):call("getActObj", tostring(actId))
    if obj  then
        obj:loadActivityRes()
        self.hasRes = true
    end
    Drequire(ccb_ui):create(self, 0)
    self.actId = actId
    self:initBase()
end

function RamadanMakePilafNode:create(actId, ccb_ui)
    local node = RamadanMakePilafNode.new(actId, ccb_ui)
    if node:initNode() then
        return node
    end
end

function RamadanMakePilafNode:initNode()
    -- dump("override me")
    return true
end

function RamadanMakePilafNode:initBase()
    if self.hasRes then
        self.ui.m_iconSpNode11:setVisible(false)
        self.ui.m_iconSpNode22:setVisible(false)
        self.ui.m_iconSpNode33:setVisible(false)
    else
        self.ui.m_iconSpNode11:setVisible(true)
        self.ui.m_iconSpNode22:setVisible(true)
        self.ui.m_iconSpNode33:setVisible(true)
    end

    self.MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()
    self.MakeController.actId = self.actId
    self.MakeController.isFirstOpen = false

    local smallCakeId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para15")
    gtblGoodsId.fakePilaf = smallCakeId
    
    local smallCakeIcon = CCCommonUtilsForLua:call("getIcon", smallCakeId)
    self.m_smallCakeIcon = smallCakeIcon
    local frame = CCLoadSprite:call("getSF", smallCakeIcon)
    if frame then
        self.ui.m_sprSamllCake:setSpriteFrame(frame)
    else
        self.ui.m_sprSamllCake:setSpriteFrame(CCLoadSprite:call("getSF", "item36001939"))
    end
    self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
    self:changeBg()

    self.ui.m_rankNode:setVisible(not CCCommonUtilsForLua:isFunOpenByKey("box_show_rate"))
end

local function createItem(strItemId, iconNode, numLable, itemCountIn)
    local itemCount = getToolCount(strItemId)
    local tbl = {itemId = strItemId, type = 0, num = itemCountIn or itemCount}
    iconNode:removeAllChildren()
    LibaoCommonFunc.createItemInfoShow(tbl, iconNode, 65, nil, numLable, nil, true)
    local bg = iconNode:getChildByTag(100)
    if bg then
        bg:setVisible(false)
    end
end

function RamadanMakePilafNode:makeTools2()
    local tools = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
    MyPrint("makeTools+++2", self.actId, tools)
    if tools then
        local data = self.MakeController:getData(self.actId)
        local tblTools = string.split(tools, ";")
        for k, v in pairs(tblTools) do
            local iconNode = self.ui["m_iconSpNode" .. (10 * k + k)]
            local labelNode = self.ui["m_iconNumLabel" .. (10 * k + k)]
            iconNode:removeAllChildren()
            createItem(v, iconNode, labelNode, data.tblDonated[v])
        end
    end
end

function RamadanMakePilafNode:makeTools()
    local tools = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
    MyPrint("makeTools+++", self.actId, tools)
    if tools then
        local tblTools = string.split(tools, ";")
        self.tblTools = tblTools
        for k, v in pairs(tblTools) do
            local btn = self.ui["m_btnTool" .. k]
            local name = "115851"
            if getToolCount(v) <= 0 then
                name = "105086"
            end
            CCCommonUtilsForLua:setButtonTitle(btn, getLang(name))
            local iconNode = self.ui["m_iconSpNode" .. k]
            local labelNode = self.ui["m_iconNumLabel" .. k]
            iconNode:removeAllChildren()
            createItem(v, iconNode, labelNode)
        end
    end
end

function RamadanMakePilafNode:changeBg()
	self.ui.m_bgNode:removeAllChildren()
    if self.bgPic and self.bgPic ~= "" then
        local spr = nil
        local frame = CCLoadSprite:call("getSF", self.bgPic .. ".png")
        if frame ~= nil then
            spr = cc.Sprite:createWithSpriteFrame(frame)
            spr:setScale(1)
        else
            spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
            spr:setScale(0.85)
        end
        self.ui.m_bgNode:addChild(spr)
    else
        local act = ActivityController:call("getActObj", self.actId)
        -- 活动图
        if act then
            local sf = act:getAdFrame()
            if sf ~= nil then
                local spr = cc.Sprite:createWithSpriteFrame(sf)
                self.ui.m_bgNode:addChild(spr)
                local sprSize = spr:getContentSize()
                spr:setScale(self:getContentSize().width / sprSize.width)
            end
        end
    end
end

function RamadanMakePilafNode:updateRedPt()
    -- local data = self.MakeController:getData(self.actId)
    -- local needRedPt = false
    local dotNum = self.MakeController:getRedDotNum(self.actId)
    self.ui.m_sprRedPoint:setVisible(dotNum > 0)
end

function RamadanMakePilafNode:updatePro()
    local data = self.MakeController:getData(self.actId)
    self.ui.m_pLabelPro:setString(data.curPro .. "/" .. data.maxPro)
    local pro = data.curPro / data.maxPro
    if pro > 1 then
        pro = 1
    end
    self.ui.m_levelBar:setScaleX(pro)
end

function RamadanMakePilafNode:updateTime()
    local data = self.MakeController:getData(self.actId)
    local lastTime = data.tasteChangeEndTime
    if lastTime > 0 then
        data.tasteChangeEndTime = data.tasteChangeEndTime - 1
        self.ui.m_labelTime:setString(getLang("500003") .. format_time(lastTime))
    else
        self.ui.m_labelTime:setString(getLang("500003") .. "00:00:00")
        if not self.hasReqNextEndTime then
            self.hasReqNextEndTime = true
            self.MakeController:reqNextEndTime()
        end
    end
end

function RamadanMakePilafNode:updateView()
    -- dump(self.MakeController, "RamadanMakePilafNode:updateView+++1", 10)
    self:makeTools()
    self:makeTools2()
    self:updatePro()
    self:updateRedPt()
    self:setUpdateTimeTimer(true)
    self:showCakeAni()
end

--使用一次制作蛋糕后刷新
function RamadanMakePilafNode:updateDonateInfo()
    self:makeTools()
    self:makeTools2()
    self:updatePro()
    self:updateRedPt()
    self:showCakeAni()
end

function RamadanMakePilafNode:onBtnStoreClick()
    -- dump("onBtnStoreClick+++")
    if self.storeView then
        -- dump("has view storeView+++")
        return
    end
    local data = self.MakeController:getData(self.actId)
    self:updateRedPt()
    self.storeView = Drequire("game.activity.RamadanActivity.RamadanMakePilafStoreView"):create(self.actId)
    self.ui.m_nodeTop:addChild(self.storeView)
    local size = self.storeView:getContentSize()
    self.storeView:setPosition(-size.width / 2, -size.height)
end

function RamadanMakePilafNode:setUpdateTimeTimer(bStart)
	if self.m_entryId then 
    	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    	self.m_entryId = nil
    end
    if bStart then
		self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
	    self:updateTime(0)
	end
end

function RamadanMakePilafNode:onEnter()
    -- dump("RamadanMakePilafNode:onEnter+++")
    registerScriptObserver(self, self.updateDonateInfo, self.MakeController.DonateItemMsg)
    registerScriptObserver(self, self.updateView, self.MakeController.MakeXXXMainDataMsg)
    registerScriptObserver(self, self.onFestivalActMainCellTouched, MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED)
    self.MakeController:reqData(self.actId)
    self.MakeController:reqCakeInStore(self.actId)
end

function RamadanMakePilafNode:onExit()
    -- dump("RamadanMakePilafNode:onExit+++")
    unregisterScriptObserver(self, self.MakeController.DonateItemMsg)
    unregisterScriptObserver(self, self.MakeController.MakeXXXMainDataMsg)
    unregisterScriptObserver(self, MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED)
    self:setUpdateTimeTimer(false)
    self.isRandomTimeInit = false
    self:onFestivalActMainCellTouched()
end

function RamadanMakePilafNode:onFestivalActMainCellTouched()
    -- dump("RamadanMakePilafNode:onFestivalActMainCellTouched+++")
    if self.storeView then
        -- dump("del storeView+++")
        self.storeView:setVisible(false)
        self.storeView:removeFromParent()
        self.storeView = nil
    end
end

function RamadanMakePilafNode:onReqHelpMakexxx()
    self.MakeController:reqHelpMakexxx({goodsId = self.curReqGoodsId, dialog1 = "110246", dialog2 = "4249993"})
end

function RamadanMakePilafNode:showDonateAni(toolIndex)
    local data = self.MakeController:getData(self.actId)
    local itemId = data.tblAllTools[toolIndex]
    local toNode = self.ui["m_iconSpNode" .. (10 * toolIndex + toolIndex)]
    local toPos = self.ui.m_nodeAni:convertToNodeSpace(toNode:convertToWorldSpace(cc.p(0, 0)))
    local fromNode = self.ui["m_iconSpNode" .. toolIndex]
    local fromPos = self.ui.m_nodeAni:convertToNodeSpace(fromNode:convertToWorldSpace(cc.p(0, 0)))
    local aniNode = CCNode:create()
    self.ui.m_nodeAni:addChild(aniNode)
    aniNode:setPosition(fromPos)
    -- dump(fromPos, "fromPos+++")
    -- dump(toPos, "toPos+++")
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(itemId), "icon") .. ".png"
    MyPrint("toolIndex, itemId, iconName+++", toolIndex, itemId, iconName)
    local iconSpr = CCLoadSprite:call("createSprite", iconName)
    aniNode:addChild(iconSpr)
    local s1 = cc.MoveTo:create(0.3, toPos)
    local s2 = cc.RotateTo:create(0.3, 720)
    local spawn = cc.Spawn:create(s1, s2)
    local action = cc.Sequence:create(spawn, cc.Hide:create())
    aniNode:runAction(action)
end

function RamadanMakePilafNode:showCakeAni()
    local data = self.MakeController:getData(self.actId)
    if not data.hasGotCake then 
        return
    end
    -- dump(data, "RamadanMakePilafNode:showCakeAni data is:")
    local function laFunc()
        local data = self.MakeController:getData(self.actId)
        createTableFlyReward(data.rewardArray)
    end
    data.hasGotCake = false
    local toNode = self.ui.m_toCakePosNode
    local toPos = self.ui.m_nodeAni:convertToNodeSpace(toNode:convertToWorldSpace(cc.p(0,0)))
    local fromNode = self.ui.m_cakeStartPot
    local fromPos = self.ui.m_nodeAni:convertToNodeSpace(fromNode:convertToWorldSpace(cc.p(0,0)))
    local aniNode = CCNode:create()
    self.ui.m_nodeAni:addChild(aniNode)
    aniNode:setPosition(fromPos)
    local iconSpr = CCLoadSprite:call("createSprite", self.m_smallCakeIcon)
    aniNode:addChild(iconSpr)
    local s1 = cc.MoveTo:create(0.3, toPos)
    local s2 = cc.RotateTo:create(0.3, 720)
    local spawn = cc.Spawn:create(s1,s2)
    local action = cc.Sequence:create(spawn, cc.Hide:create(), cc.CallFunc:create(laFunc))
    aniNode:runAction(action)
end

function RamadanMakePilafNode:showItemGetView(itemId)
    -- dump(itemId, "showItemGetView+++163")
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
end

function RamadanMakePilafNode:donateItem(itemIndex)
    local data = self.MakeController:getData(self.actId)
    local itemId = data.tblAllTools[itemIndex]
    if getToolCount(itemId) <= 0 then
        self:showItemGetView(itemId)
        return false
    end
    local tipsDialog =  self.MakeController:getDonateTip(self.actId, itemId)
    self:changeTip(tipsDialog)
    self.MakeController:reqDonateItem(self.actId, itemId)
    return true
end

function RamadanMakePilafNode:changeTip(tip)
    -- dump(tip,"changeTip+++")
    if not tip then 
		tip = self.MakeController:getRandomTip(self.actId)
	end
	if not tip then 
		return
    end
	-- dump(tip,"changeTip+++2")
    self.ui.m_nodeTalk:setVisible(true)
	self.ui.m_talkTip:setString(getLang(tip))
	--适配气泡
	local current_width = self.ui.m_talkTip:getContentSize().width
	if current_width > 380 then
		self.ui.m_talkTip:setDimensions(380,0)
		current_width = 380
	end
	self.ui.m_talkQiPaoSpr:setPreferredSize(cc.size(current_width+30, 64))
	self.ui.m_talkTip:stopAllActions()
	local function laFunc()
        self.ui.m_nodeTalk:setVisible(false)
    end
    local funcall1= cc.CallFunc:create(laFunc)
	self.ui.m_talkTip:runAction(cc.Sequence:create(cc.DelayTime:create(3.0), funcall1))
end

function RamadanMakePilafNode:onGetTool1BtnClick()
    if self:donateItem(1) then
        self:showDonateAni(1)
    end
end

function RamadanMakePilafNode:onGetTool2BtnClick()
    if self:donateItem(2) then
        self:showDonateAni(2)
    end
end

function RamadanMakePilafNode:onGetTool3BtnClick()
    if self:donateItem(3) then
        self:showDonateAni(3)
    end
end

function RamadanMakePilafNode:onClickDesc()
    local view = Drequire("game.activity.RamadanActivity.RamadanMakePilafDisplayView"):create(self.actId)
    PopupViewController:call("addPopupView", view)
end

function RamadanMakePilafNode:onBtnRankClick()
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
    local view = Drequire("game.FestivalActivities.FestivalActivitiesRankListView"):create(self.actId)
    PopupViewController:call("addPopupInView", view)
end

return RamadanMakePilafNode
