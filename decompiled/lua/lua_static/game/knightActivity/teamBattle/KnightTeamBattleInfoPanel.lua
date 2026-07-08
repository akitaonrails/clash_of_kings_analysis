--@Description: 作战准备期点击玩家头像后弹出的信息面板
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-05 11:47:11

local KnightTeamBattleInfoPanel = class("KnightTeamBattleInfoPanel",cc.Layer)
local KnightBattleInfoCell = class("KnightBattleInfoCell",cc.Node)

local FontColor = {
    white = cc.c3b(222,222,222),
    yellow = cc.c3b(236,220,170)
}

local TitleType = {
    PlayerName = 1, --名称
    Props = 2,  --属性
    -- Soldier = 3, --配兵
    Position = 3 --站位
}

function KnightTeamBattleInfoPanel:ctor(parent)
    utils.getExtendClass( "Template_ui" ):create(self,"KnightTeamBattleInfoLayer.ccbi",0,nil,true,{})
    self.m_parent = parent
    self:initLayer()
end

function KnightTeamBattleInfoPanel:initLayer()
    local viewSize = self.ui.m_listNode:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(scrollView)
    self.scrollView = scrollView 
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(false)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
end

function KnightTeamBattleInfoPanel:setInfo(pInfo)
    self.m_info = pInfo
    self.scrollView:getContainer():removeAllChildren()
    local t = {}
    t[TitleType.PlayerName] = {name=pInfo.name,title = pInfo.title or ""}
    t[TitleType.Props] = {}
    for id,value in pairs(pInfo.effect) do
        local name = CCCommonUtilsForLua:getPropByIdGroup("lordDetails",id,"name")
        table.insert(t[TitleType.Props],{name=getLang(name),value=value})
    end
    -- t[TitleType.Position]=pInfo --不显示位置信息
    
    local startPos = 0
    for i=#t, 1, -1 do
        local cell = KnightBattleInfoCell.new(i,t[i],self.m_parent)
        local height = cell:getHeight()        
        startPos  = startPos + height
        cell:setPosition(ccp(20,startPos))
        self.scrollView:addChild(cell)
    end
    local offsetY = startPos+20

    self.scrollView:setContentSize(cc.size(450,offsetY))
    local viewSize = self.ui.m_listNode:getContentSize()
    self.scrollView:setContentOffset(ccp(0,viewSize.height - offsetY))
    self:setPositionY((1-pInfo.index)*150)    
end

function KnightTeamBattleInfoPanel:onTouchBegan(x,y)
    if isTouchInside(self.ui.m_touchLayer ,x,y) then
        return false
    end
    return true
end

function KnightTeamBattleInfoPanel:onTouchMoved(x,y)
end

function KnightTeamBattleInfoPanel:onTouchEnded(x,y)
    if not isTouchInside(self.ui.m_touchLayer ,x,y) then
        self:removeFromParent()
    end
end

------------------------Cell------------------
function KnightBattleInfoCell:ctor(type,info,parent)
    self.parent = parent
    self.height = 0
    if type == TitleType.PlayerName then
        self:setPlayerName(info)
        return
    end
    if type == TitleType.Props then
        self:setBattleProps(info)
        return
    end

    if type == TitleType.Soldier then
        self:setSoldiers(info)
        return
    end
    
    if type == TitleType.Position then
        self:setPositionInfo(info)
        return
    end
end

function KnightBattleInfoCell:setPlayerName(info)
    self.height = 60
    local nameLbl = self:createLabel(info.name,18,FontColor.white)
    self:addChild(nameLbl)
    local titleLbl = self:createLabel(info.title,18,FontColor.white)
    titleLbl:setPositionY(-25)
    self:addChild(titleLbl)
end

function KnightBattleInfoCell:setBattleProps(info)
    self.height = 50 + 30 * #info
    local nameLbl = self:createLabel(getLang("682048"),18,FontColor.yellow)
    self:addChild(nameLbl)
    -- local btn = self:createButton("隐藏")
    -- btn:setPosition(ccp(350,-15))
    -- self:addChild(btn)
    local y = -30
    for _, v in pairs(info) do
        local lbl = self:createLabel(v.name..":"..v.value,18,FontColor.yellow)
        lbl:setPositionY(y)
        self:addChild(lbl)
        y  = y - 30
    end
end

function KnightBattleInfoCell:setSoldiers(info)
    self.height = 30 + 25 * #info
    local nameLbl = self:createLabel(getLang("682050"),18,FontColor.yellow) --配兵
    self:addChild(nameLbl)
    local y = -30
    for _, v in pairs(info) do
        local lbl = self:createLabel(v.name..":"..v.value,18,FontColor.yellow)
        lbl:setPositionY(y)
        self:addChild(lbl)
        y  = y - 25
    end
end

function KnightBattleInfoCell:setPositionInfo(info)
    self.height = 65
    local nameLbl = self:createLabel(getLang("682054"),18,FontColor.yellow) --682054=当前目标
    self:addChild(nameLbl)
    local titleLbl = self:createLabel(info.index,18,FontColor.yellow)
    titleLbl:setPositionY(-25)
    self:addChild(titleLbl)
    if PlayerInfoController:getUid() ~= info.uid and not info.isReady then
        local btn = self:createButton(getLang("682055"),function (  )
            self:reqExchangePos(info)
        end) --换位
        btn:setPosition(ccp(350,-12.5))
        self:addChild(btn)
    end
end

function KnightBattleInfoCell:reqExchangePos(pInfo)
    self.parent:reqExchangePosition(pInfo)
end

function KnightBattleInfoCell:getHeight()
    return self.height
end

function KnightBattleInfoCell:createLabel(text,size,color)    
    local label = cc.Label:createWithSystemFont(text, "Helvetica", size, cc.size(0.0,0))   
    label:setColor(color)
    label:setAnchorPoint(ccp(0,0.5))
    return label
end

function KnightBattleInfoCell:createButton(title,func)
    local btn = cc.ControlButton:create(title, "Helvetica", 18)
	btn:setPreferredSize(cc.size(100, 30))
	btn:setAnchorPoint(cc.p(0.5, 0.5))
	CCCommonUtilsForLua:call("setButtonSprite", btn, "BTN_huanganniu.png")

	local function onSure( ... )
        if func then
            func()
        end
	end
	btn:addHandleOfControlEvent(onSure, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
	return btn
end

return KnightTeamBattleInfoPanel

