
local PveNpcInfoView = class("PveNpcInfoView", 
	function() 
		return PopupBaseView:create() 
	end
)

PveNpcInfoView.__index = PveNpcInfoView

function PveNpcInfoView:create(level)
	MyPrint("-------call PveNpcInfoView:create -----")
	local view = PveNpcInfoView.new()
	if view:initBase(level) == true then
		return view
	end
	return nil
end

function PveNpcInfoView:initBase(level)
    if self:init(true, 0) == false then
        return false    
    end

    self.level = level
        
    local winSize = getWinSize()

    self:setContentSize(winSize)
    self:setIsHDPanel(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 3, true)
    CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/PveNpcDetailView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveMainBoxlist loadccb error")
        return false
    end
    MyPrint("PveNpcInfoView:initBase")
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
    self.m_desLabel:setString(getLang("4502019"))
    self.m_lblLevelRecord:setString(getLang("52052081"))

    self.PveController = require("game.Training.PveController").getInstance()
    self.PveDataController = require("game.Training.PveDataController").getInstance()

    if self.PveDataController:isInEndlessView() then
        self:getEndlessInfo()
    else
        self:initArmy()
        self:initNpcHero(self.armyInfo)
        self:refreshListViewDown()
        self:refreshListViewNpc()
    end

    CCCommonUtilsForLua:setButtonTitle(self.m_pBtnStart, getLang("2000312"))

    local PveDataController = require("game.Training.PveDataController")
    if self.level == self:getCurStage() and (not PveDataController:hasPassMax()) then
        self.m_pBtnStart:setEnabled(true)
    else
        self.m_pBtnStart:setEnabled(false)
    end

    return true
end


function PveNpcInfoView:initArmy()
    local PveController = require("game.Training.PveController")
    local PveDataController = require("game.Training.PveDataController")
    local group = PveDataController.getInstance().groupId
    self.armyInfo = PveController.getInstance():getArmyInfo(group,self.level)
    self.m_data =  string.split(self.armyInfo.army,"|")

    if self.level < self:getCurStage() and self.m_data then
        local tmp = {}
        for i, v in ipairs(self.m_data) do
            local list = string.split(v,";")
            if #list == 3 then
                list[2] = "0"
                table.insert(tmp, table.concat(list, ";"))
            end

        end
        self.m_data = tmp
    end

    --Dprint("@@ inita ", group, self.level)
    --dump(self.armyInfo, "@@ initArmy")

    self.m_heroDesLabel2:setString(getLang(self.armyInfo.desc))

    if self.level == self:getCurStage() then

        GameController:call("getInstance"):call("showWaitInterface")

        local cmd = Drequire("game.Training.command.PveGetCurrentArmyInfoCmd"):create(function(tbl)
                -- dump(tbl,"@@ PveNpcInfoView:initArmy", 10)
                GameController:call("getInstance"):call("removeWaitInterface")
                if tbl.army then
                    --Dprint("@@ @@ PveNpcInfoView --- arm")
                    self.m_data =  string.split(tbl.army,"|")
                    --self:refreshListViewDown()
                    --self:refreshListViewNpc()
                    self.m_tabView:reloadData()
                    self.m_tabView2:reloadData()
                end
            end,
            function(tbl)
                GameController:call("getInstance"):call("removeWaitInterface")
            end)
        cmd:sendAndRelease()
    end

end

-- 玩家打到的关卡
function PveNpcInfoView:getCurStage()
    local PveDataController = require("game.Training.PveDataController")
    local stage = PveDataController.getInstance():getCurStage()
    return stage
end

function PveNpcInfoView:initNpcHero( data )
    --local id = data.heroId
    local id = data.heroid
    --Dprint("@@ initnpv",id)
    local HeroManager = require("game.hero.HeroManager")
    local herodata = HeroManager.getHeroInfoById(id)
    --dump(herodata,"herodata")
    local name  = CCCommonUtilsForLua:getPropByIdGroup("general_base",id, "name")
    local picName = CCCommonUtilsForLua:getPropByIdGroup("general_base",id, "pic")..".png"
    local desc  = CCCommonUtilsForLua:getPropByIdGroup("general_base",id, "desc")
    --if herodata.level == nil then
    --    herodata.level = 1
    --end
    --local level = string.format("Lv.%d",herodata.level)
    local headIcon = CCLoadSprite:call("createSprite", picName)
    headIcon:setAnchorPoint(cc.p(0.5, 0.5))
    headIcon:setScale(0.5)
    self.m_headNodeHero:removeAllChildren()
    self.m_headNodeHero:addChild(headIcon)
    --self.m_lvLabel:setString(level)
    self.m_nameLabelHero:setString(getLang(name))
    -- self.m_nameLabelHero:setString(getLang(desc))
    self.npc_id = data.npc_id

    self.m_pLvBg:setVisible(false)
    self.m_lvLabel:setVisible(false)
end

function PveNpcInfoView:onEnter( ... )
    registerScriptObserver(self, self.closeSelf, "MsgHeroPveCheckTop1Report")
end

function PveNpcInfoView:onExit( ... )
    unregisterScriptObserver(self, "MsgHeroPveCheckTop1Report")
end

function PveNpcInfoView:refreshListViewDown(  )
    -- local data = PveDataController:getInstance():getNpcDataBy(self.npc_id)
    -- dump(data,"npc_data")

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 200, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 202, true)
    self.m_titleLabel:setString(getLang("4502016")) -- 4502016=敌人战报
 
    -- dump(self.m_data,"m_data")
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

function PveNpcInfoView:refreshListViewNpc( )
    --local buff_tmp = CCCommonUtilsForLua:getPropByIdGroup("test_hero_spirit", self.npc_id, "buff_show")
    --MyPrint("buff_tmp ",buff_tmp)
    local buff_tmp = self.armyInfo.buff_show
    self.buff_data = string.split(buff_tmp,"|")

    if self.PveDataController:isInEndlessView() then
        self.buff_data = self.PveDataController:dealWithEndlessBuffData(self.buff_data)
    end

     local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex2(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView2(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell2(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable2(tab, idx) end

     local list_size = self.m_listNode3:getContentSize()
    self.m_tabView2 = require("game.utility.TableViewMultiCol").new(list_size)
    self.m_tabView2:setDelegate(delegate)
    self.m_tabView2:setDirection(kCCScrollViewDirectionVertical)
    self.m_tabView2:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.m_listNode3:addChild(self.m_tabView2)
    self.m_tabView2:reloadData()
    self.m_tabView2:setPosition(cc.p(0, 0))
end

function PveNpcInfoView:gridAtIndex2(table, idx)
    if idx >= #self.buff_data then
        return nil
    end
    local data  = self.buff_data[idx + 1]
    Drequire("game.Training.PveNpcArmyCardCell")
    local cell = PveNpcLabelCell:create(data)
    return cell
end

function PveNpcInfoView:numberOfCellsInTableView2(table)
    return self:getSize(self.buff_data)
end

function PveNpcInfoView:numberOfCellsInBoxTableView2(table)
    return 2
end

function PveNpcInfoView:numberOfGridsInCell2(multiTable)
    return 1
end


function PveNpcInfoView:gridSizeForTable2(table)
        return 560, 32
end

function PveNpcInfoView:getSize( table )
    local size = 0
    for k,v in pairs(table) do
        if table[size + 1] ~= nil then
            size = size + 1
        end
    end
    return size
end


function PveNpcInfoView:gridAtIndex(table, idx)
    if idx >= #self.m_data then
        return nil
    end
    local data  = self.m_data[idx + 1]
    local cell = Drequire("game.Training.PveNpcArmyCardCell"):create(data)
    return cell
end

function PveNpcInfoView:numberOfCellsInTableView(table)
    return 4
end

function PveNpcInfoView:numberOfCellsInBoxTableView(table)
    return #self.heroData / 2
end

function PveNpcInfoView:numberOfGridsInCell(multiTable)
    return 2
end

function PveNpcInfoView:gridBoxSizeForTable( ... )
    return 150, 150
end

function PveNpcInfoView:gridSizeForTable(table)
        return 300, 100
end


function PveNpcInfoView:initTouch( ... )
       function onTouch(eventType, x, y)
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


function PveNpcInfoView:onTouchBegan(x, y)
    if touchInside(self.m_touchNode, x, y) then
        return false
    end
    return true
end

function PveNpcInfoView:onTouchMoved(x, y)

end

function PveNpcInfoView:onTouchEnded(x, y)
    -- PopupViewController:call("goBackPopupView")
    PopupViewController:call("removePopupView",self)
end


function PveNpcInfoView:onBtnStart()
    local isEndless = self.PveDataController:isInEndlessView() and "1" or "0"
    PopupViewController:call("getInstance"):call("removePopupView",self);

    if CCCommonUtilsForLua:isFunOpenByKey("new_battle_view_pve_lua") then
        local view = Drequire("game.CommonPopup.BattleView"):createViewForPve(0, 0, PveTrainingType.PveHeroTraining, self.level, isEndless) -- PveHeroTraining = -1
        if view ~= nil then
            PopupViewController:call("addPopupInView", view)
        end
    else
        local dict = CCDictionary:create()
        --self.base_id = 1
        --dict:setObject(CCString:create(self.m_pos), "XXindex")
        dict:setObject(CCString:create(self.level), "levelIndex")
        dict:setObject(CCString:create(isEndless), "isEndless")
        dict:setObject(CCString:create("OpenBattleMarchViewForPve"), "name")
        --MyPrint("@@ PveTilePopUp:onControlButton3 create index",self.m_index,"pos ",self.m_pos)
        LuaController:call("openPopViewInLua", dict)
    end
end

function PveNpcInfoView:onClickLevelDetail()
    local view = Drequire("game.Training.PveLevelDetailInfoView"):create(self.level)
    PopupViewController:call("addPopupView", view)
end

function PveNpcInfoView:getEndlessInfo()
    self.m_btnLevelDetail:setVisible(true)
    local this = self
    utils.requestServer( 'endlessChall.getEnemyInfo', {{"stage",CCInteger:create(self.level)}}, true, function ( tbl )
        -- dump( tbl, 'endlessChall.getEnemyInfo,,,' , 10)
        this.armyInfo = {}
        this.armyInfo.army = tbl.army or ""
        this.armyInfo.buff_show = tbl.buff or ""
        this.armyInfo.heroid = tbl.generalId or ""
        this.m_data =  string.split(this.armyInfo.army,"|")

        if this.level < this:getCurStage() and this.m_data then
            local tmp = {}
            for i, v in ipairs(this.m_data) do
                local list = string.split(v,";")
                if #list == 2 then
                    list[2] = "0"
                    table.insert(tmp, table.concat(list, ";"))
                end

            end
            this.m_data = tmp
        end

        this:initNpcHero(this.armyInfo)
        this:refreshListViewDown()
        this:refreshListViewNpc()
        this.m_titleLabel:setString(string.format( "%s(%s%d)", getLang("4502016"), getLang("52052120"), atoi(this.level)))
    end )
end

return PveNpcInfoView
