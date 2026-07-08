-- local CivilizationUpgradeCell = require("game.civilization.prestige.CivilizationUpgradeCell")
CivilizationUpgradeView = class("CivilizationUpgradeView", function() return PopupBaseView:call("create") end)
CivilizationUpgradeView.__index = CivilizationUpgradeView
ccb["CivilizationUpgradeView"] = ccb["CivilizationUpgradeView"] or {}

local CivilizationUpgradeCell = class("CivilizationUpgradeCell",
    function()
        return CCTableViewCell:new()
    end
)
CivilizationUpgradeCell.__index = CivilizationUpgradeCell
local pointDistance = 30
local changeAdDeltTime = 3
local changeAdAllTime = 12
local pointSprTag = 999
local tableViewWidth = 160
local tableViewHeight = 160
local tableViewWidthAll = 430
local nowIdx = 0
local bigScale = 1.5
-------------------------CivilizationUpgradeCell Start-------------------------
local UpgradeCellSize = cc.size(160, 160)
function CivilizationUpgradeCell:create(tbl, _touchFunc)
    --初始化界面
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""

    ccbiURL = "ccbi/CivilizationUpgradeCell.ccbi"
    self.m_bIsPad = m_bIsPad
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        print("ActivityBankView loadccb error")
        return false
    end
    self:setContentSize(UpgradeCellSize)
    self:addChild(nodeccb)
    self.touchFunc = _touchFunc

    local touchLayer = cc.Layer:create()
    function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:addChild(touchLayer)
    touchLayer:setTouchEnabled(true)
    touchLayer:registerScriptTouchHandler(onTouch)
    touchLayer:setSwallowsTouches(false)
    self._touchLayer = touchLayer

    self:refresh(tbl, index)
    return self
end

function CivilizationUpgradeCell:refresh(tbl , index)
    local sf = ""
    local lableName = ""
    local desContent = ""
    self.m_tbl = tbl
    if tbl and tbl.type and tbl.id then
        if tonumber(tbl.type) == 1 then -- 英雄
            sf = CCCommonUtilsForLua:call("getPropById", tostring(tbl.id), "pic")
            lableName = CCCommonUtilsForLua:call("getPropById", tostring(tbl.id), "name")
            desContent = getLang(CCCommonUtilsForLua:getPropById(tostring(tbl.id) , "desc"))
        elseif tonumber(tbl.type) == 2 then -- 龙
            sf = CCCommonUtilsForLua:call("getPropById", tostring(tbl.id), "head_icon")
            lableName = CCCommonUtilsForLua:call("getPropById", tostring(tbl.id), "name")
            desContent = getLang(CCCommonUtilsForLua:getPropById(tostring(tbl.id) , "desc"))
        elseif tonumber(tbl.type) == 3 then -- buff
            sf = CCCommonUtilsForLua:call("getPropById", tostring(tbl.id), "effect_icon")
            lableName = CCCommonUtilsForLua:call("getPropById", tostring(tbl.id), "dialog")

            local featureData = CivilizationController:getCivilizationFeatureIdTbl()
            local buff = featureData[tbl.id]
            if buff then
                dump(buff, "feature is: ")
                desContent = getLang(buff.effect_dialog, buff.effectValue)
            end
        end
    end
    sf = sf .. ".png"
    lableName = getLang(lableName)
    self.m_iconNode:removeAllChildren()
    if (sf) then
        self.pic = CCLoadSprite:call("createSprite", sf)
        if self.pic then
            self.m_iconNode:addChild(self.pic)
        end
    end
    if lableName then
        self.m_nameLabel:setString(lableName)
        self.m_desName = lableName
    end
    self.m_desContent = desContent
end

function CivilizationUpgradeCell:onTouchBegan(x, y)
    self.touchType = nil
    local baseNode = self.m_iconBg
    if touchInside(baseNode, x, y) then
        self.touch_x = x
        self.touch_y = y
        self.touchType = 1
        self.touchFunc(true, self.m_desName, self.m_desContent)
        return true
    end
end
function CivilizationUpgradeCell:onTouchMoved(x, y)
    if self.touchType == 1 then
        if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
            self.touchFunc(false)
            self.touchType = nil
        end
    end
end
function CivilizationUpgradeCell:onTouchEnded(x, y)
    if self.touchType then
        self.touchFunc(false)
        self.touchType = nil
    end
end
-------------------------CivilizationUpgradeCell End-------------------------

function CivilizationUpgradeView:create()
    local ret = CivilizationUpgradeView.new()
    Drequire("game.civilization.prestige.CivilizationUpgradeView_ui"):create(ret, 1)
    if ret:initView() == false then
      return nil
    end
    return ret
end

function CivilizationUpgradeView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
    if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
        CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
    end
    CCLoadSprite:call("loadDynamicResourceByName", "science")

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 5, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 310, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 105, true)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self.animationManager = ccb["CivilizationUpgradeView"]["mAnimationManager"]
    self.animationManager:runAnimationsForSequenceNamed("Default Timeline")
    -- self.ui.m_downDesNode:setVisible(false)
    self.ui.m_desLabel:setString(getLang("5530125"))

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_descBaseNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode
    self:refreshUI()
    return true;
end

function CivilizationUpgradeView:refreshUI(  )
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("110031"))
    local curPrestige = CivilizationController:getCivilizationPrestige()
    local curCivType = CivilizationController:getCivilizationType()
    if curCivType ~= 0 and curCivType > 0 then
        local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
        -- 声望等级数据
        local data = CivilizationController:getReputationLevelDatabyPoint(curPrestige)
        if data then
            local dialog = ""
            if data.value then
                dialog = getLang(data.dialog) .. getLang(data.value)
            else
                dialog = getLang(data.dialog)
            end
            self.ui.m_numLabel:setString(dialog)
            local color = CivilizationController:getTitleColorByLevel(level)
            self.ui.m_numLabel:setColor(color)
            self.ui.m_prestigeLabel:setString(getLang("5530029"))
            local preLblSize = self.ui.m_prestigeLabel:getContentSize()
            local preLblPosY = self.ui.m_prestigeLabel:getPositionY()
            self.ui.m_numLabel:setPositionY(preLblPosY - preLblSize.height/2 - 20)

            if data.icon then
                local sprName = data.icon..".png"
                local spr = CCLoadSprite:call("createSprite",sprName)
                if spr then
                    self.ui.node_icon:addChild(spr)
                end
            end
            -- local buffData = CivilizationController:getCivilizationBuffByLevel(curCivType, level)
        end
        local xmlData = CivilizationController:getCivilizationXMLData()
        local unLockTbl = {}
        self.m_dataTbl = {}
        for k,v in pairs(xmlData) do
            if curCivType == tonumber(v.type) then
                unLockTbl = v
                break
            end
        end
        if unLockTbl and unLockTbl.feature then
            for k,v in pairs(unLockTbl.feature) do
                if tonumber(v.unlock_level) <= level then
                    if (v.type == 3 and tonumber(v.unlock_level) < level) then
                    else
                        table.insert(self.m_dataTbl , v)
                    end
                end
            end
        end
        if self.m_dataTbl and #self.m_dataTbl > 0 then
            self:changeTableList(self.m_dataTbl)
        end
    end
end

function CivilizationUpgradeView:onEnter()
    self:call("setTouchEnabled",true)
end

function CivilizationUpgradeView:onExit()
    self:call("setTouchEnabled",false);
end

function CivilizationUpgradeView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.node_bg, x, y) then
        return true
    end
    return false
end

function CivilizationUpgradeView:onTouchEnded(x, y)
    self:call("closeSelf")
end

function CivilizationUpgradeView:changeTableList( tbl )
    local function _touchFunc(beShow, name, content)
        if beShow then
            self.descNode:setVisible(true)
            self.descNode:call("setItemNameAndContent", name, content)
            local contentSize = self.descNode:getContentSize()
            self.descNode:setPositionY(contentSize.height/2)
        else
            self.descNode:setVisible(false)
        end
    end

    local function createFunc(index)
        return CivilizationUpgradeCell.new():create(tbl[index + 1] , _touchFunc)
    end

    local function refreshFunc(cell, index)
        cell:refresh(tbl[index + 1] , index)
    end

    local function _numFunc()
        return #tbl
    end

    local viewWidth = math.min(math.max(tableViewWidth * (#tbl) , tableViewWidth) , tableViewWidthAll)
    local viewSize = self.ui.m_listNode:getContentSize()
    self.m_tableViewList = Drequire("game.utility.TableViewExt").new({
        size = viewSize,
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellNum     = #tbl,
        cellSize    = cc.size(tableViewWidth, tableViewHeight),
        numFunc     = _numFunc,
    })

    self.ui.m_listNode:removeAllChildren()
    self.ui.m_listNode:addChild(self.m_tableViewList)

    self.maxOffset = self.m_tableViewList:maxContainerOffset()
    self.minOffset = self.m_tableViewList:minContainerOffset()
end

function CivilizationUpgradeView:onClickCell(tbl , index)
end

function CivilizationUpgradeView:onLeftButtonClick()
    local curOffset = self.m_tableViewList:getContentOffset()
    curOffset.x = curOffset.x - tableViewWidth
    if curOffset.x < self.minOffset.x then
        curOffset.x = self.minOffset.x
    end
    self.m_tableViewList:setContentOffsetInDuration(curOffset, 0.2)
end

function CivilizationUpgradeView:onRightButtonClick()
    local curOffset = self.m_tableViewList:getContentOffset()
    curOffset.x = curOffset.x + tableViewWidth
    if curOffset.x > self.maxOffset.x then
        curOffset.x = self.maxOffset.x
    end
    self.m_tableViewList:setContentOffsetInDuration(curOffset, 0.2)
end

function CivilizationUpgradeView:onRewardBtnClick(  )
    self:call("closeSelf")
end
return CivilizationUpgradeView