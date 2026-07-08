
--[[
    CiviMiracleArmyDetailView
    奇迹保卫战-敌人信息界面
]]

local CiviMiracleArmyDetailView = class("CiviMiracleArmyDetailView", 
    function() 
        return PopupBaseView:create() 
    end
)

CiviMiracleArmyDetailView.__index = CiviMiracleArmyDetailView

function CiviMiracleArmyDetailView:create(info)
    local view = CiviMiracleArmyDetailView.new()
    if view:initBase(info) == true then
        return view
    end
    return nil
end

function CiviMiracleArmyDetailView:initBase(info)
    if self:init(true, 0) == false then
        return false    
    end
        
    local winSize = getWinSize()

    self:setContentSize(winSize)
    self:setIsHDPanel(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 3, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/CiviMiracleArmyDetailView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveMainBoxlist loadccb error")
        return false
    end

    self:addChild(nodeccb)
    if  CCCommonUtilsForLua:isIosAndroidPad() then 
        self:setScale(2.4)
    end

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self:initTouch()
    self.m_titleLabel:setString(getLang("4502016"))
    self.m_desLabelHero:setString(getLang("4502017"))
    self.m_desLabelSoldier:setString(getLang("4502018"))

    self:initArmy(info)
    self:initNpcHero(self.armyInfo)
    self:refreshListViewDown()

    CCCommonUtilsForLua:setButtonTitle(self.m_pBtnStart, getLang("101274"))
    return true
end

function CiviMiracleArmyDetailView:initArmy(info)
    self.m_info = info
    self.armyInfo = info
    self.m_data = self.m_info.soldiers or {}
    self.m_heroDesLabel2:setString(getLang(self.armyInfo.desc))
end

function CiviMiracleArmyDetailView:initNpcHero( data )
    local id = data.heroid
    local HeroManager = require("game.hero.HeroManager")
    local herodata = HeroManager.getHeroInfoById(id)
    local name  = CCCommonUtilsForLua:getPropByIdGroup("general_base",id, "name")
    local picName = CCCommonUtilsForLua:getPropByIdGroup("general_base",id, "pic")..".png"
    local desc  = CCCommonUtilsForLua:getPropByIdGroup("general_base",id, "desc")

    local headIcon = CCLoadSprite:call("createSprite", picName)
    headIcon:setAnchorPoint(cc.p(0.5, 0.5))
    headIcon:setScale(0.5)
    self.m_headNodeHero:removeAllChildren()
    self.m_headNodeHero:addChild(headIcon)
    self.m_nameLabelHero:setString(getLang(name))
    self.npc_id = data.npc_id

    self.m_pLvBg:setVisible(false)
    self.m_lvLabel:setVisible(false)
end

function CiviMiracleArmyDetailView:onEnter( ... )
    -- body
end

function CiviMiracleArmyDetailView:onExit( ... )
    -- body
end

function CiviMiracleArmyDetailView:refreshListViewDown(  )
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 200, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 202, true)
    self.m_titleLabel:setString(getLang("4502016")) -- 4502016=敌人战报

    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    local list_size = self.m_listNode:getContentSize()
    self.m_tabView = require("game.utility.TableViewMultiCol").new(list_size)
    self.m_tabView:setDelegate(delegate)
    self.m_tabView:setDirection(kCCScrollViewDirectionVertical)
    self.m_tabView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.m_listNode:addChild(self.m_tabView)
    self.m_tabView:reloadData()
    self.m_tabView:setPosition(cc.p(0, 0))
end

function CiviMiracleArmyDetailView:gridAtIndex(table, idx)
    if idx >= #self.m_data then
        return nil
    end
    local data  = self.m_data[idx + 1]

    local str = string.join(";", data.armyId, data.count, data.star)
    local cell = Drequire("game.Training.PveNpcArmyCardCell"):create(str)
    return cell
end

function CiviMiracleArmyDetailView:numberOfCellsInTableView(table)
    return math.ceil(#self.m_data/2)
end

function CiviMiracleArmyDetailView:numberOfGridsInCell(multiTable)
    return 2
end

function CiviMiracleArmyDetailView:gridBoxSizeForTable( ... )
    return 150, 150
end

function CiviMiracleArmyDetailView:gridSizeForTable(table)
    return 300, 100
end


function CiviMiracleArmyDetailView:initTouch( ... )
    local function onTouch(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
end


function CiviMiracleArmyDetailView:onTouchBegan(x, y)
    if touchInside(self.m_touchNode, x, y) then
        return false
    end
    return true
end

function CiviMiracleArmyDetailView:onTouchMoved(x, y)

end

function CiviMiracleArmyDetailView:onTouchEnded(x, y)
    PopupViewController:call("removePopupView",self)
end


function CiviMiracleArmyDetailView:onBtnStart()
    PopupViewController:call("removePopupView",self)
end

return CiviMiracleArmyDetailView
