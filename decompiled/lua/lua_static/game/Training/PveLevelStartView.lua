-- 
local PveLevelStartView = class("PveLevelStartView", 
	function() 
		return PopupBaseView:create() 
	end
)

PveLevelStartView.__index = PveLevelStartView


local PveController = require("game.Training.PveController")

function PveLevelStartView:create(levelIndex,star)
	MyPrint("-------call PveLevelStartView:create -----")
	local view = PveLevelStartView.new()
	if view:initBase(levelIndex,star) == true then
		return view
	end
	return nil
end

function PveLevelStartView:initBase(levelIndex,star)
    if self:init(true, 0) == false then
        return false    
    end
    self.m_index = levelIndex
    MyPrint("PveLevelStartView item num",self.m_data)
    local winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(winSize)
    self:setIsHDPanel(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 3, true)
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/HeroPveLevelDetailView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveLevelStartView loadccb error")
        return false
    end
    MyPrint("PveLevelStartView:initBase")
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

    self.m_titleLabel:setString(_lang_2("4502045",PveDataController:getInstance().period,self.m_index))
    self.m_haveLabel:setString(getLang("111122"))--已经获得
    -- self.m_desLabel1:setString(getLang("4502046"))--已经消灭战力
    -- self.m_desLabel2:setString(getLang("4502047"))--关卡内剩余战力
    self.m_rewardLabel:setString(getLang("164838"))-- 可能获得
    CCCommonUtilsForLua:setButtonTitle(self.m_okButton, getLang("137531"))
    self.m_okButton:setEnabled(false)
    local cmd =  Drequire("game.Training.PveGetLevelDetail"):create(self.m_index)
    cmd:send()
    for i = 1,tonumber(star) ,1 do 
        self["m_starSprite" ..tostring( i ) ]:setVisible(true)
    end
    self.waitData = true
    return true
end

function PveLevelStartView:onCloseButtonClick( ... )
     PopupViewController:call("removePopupView",self)
end

function PveLevelStartView:onOkButtonClick( ... )
    if  self.waitData == true then 
        return 
    end
     MyPrint("PveLevelStartView:onOkButtonClick",self.m_index)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TrainingBattleMapView"), "name")
    dict:setObject(CCString:create(self.m_index ), "level")
    LuaController:call("openPopViewInLua", dict)
    PopupViewController:call("removePopupView",self)
end

function PveLevelStartView:onEnter( ... )
    local function onRefresh(ref)
        self:setInfo(ref)
    end
    local handler = self:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self,handler,"MsgGetLevelInfo") 
end

function PveLevelStartView:onExit( ... )
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgGetLevelInfo")   
end

function PveLevelStartView:setInfo( ref )

    local tmp = dictToLuaTable(ref)
    dump(tmp,"PveLevelStartView:setInfo")
    self.m_data = tmp.params.rewardArray

    self:refreshListViewDown()
    self.waitData = false
    self.killPower = tmp.params.killPower
    self.m_desLabel1:setString(getLang("4502046",self.killPower))--已经消灭战力
    local leftPower = self:getLeftEnemyPower(tmp.params.enemyArray)
    MyPrint("leftPower =",leftPower)
    self.m_desLabel2:setString(_lang_1("4502047",leftPower))--关卡内剩余战力
     self.m_okButton:setEnabled(true) 
end

function PveLevelStartView:refreshListViewDown(  )
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end
    self.m_listNode:removeAllChildren()
    local list_size = self.m_listNode:getContentSize()
    self.m_tabView = require("game.utility.TableViewMultiCol").new(list_size)
    self.m_tabView:setDelegate(delegate)
    self.m_tabView:setDirection(kCCScrollViewDirectionHorizontal)
    -- self.m_tabView:setVerticalFillOrder(kCCTableViewFillTopDown)  
    self.m_listNode:addChild(self.m_tabView)
    self.m_tabView:reloadData()
    self.m_tabView:setPosition(cc.p(0, 0))
end

function PveLevelStartView:getLeftEnemyPower( enemyArray )
    local total = 0
    dump(enemyArray,"enemyArray")
    for k,v in pairs(enemyArray) do 
        local str_army = v.army
        local army_info = string.split(str_army, "|")
        if army_info ~= nil then 
            for kk,vv in pairs(army_info) do 
                local army_d = string.split(vv, ";")
                if army_d ~= nil then  
                    local arm_id = army_d[1]
                    local count  = tonumber(army_d[2])
                    local power  =  CCCommonUtilsForLua:getPropByIdGroup("arms",arm_id, "power")
                    MyPrint("arm_id",arm_id,"power",power,"count ",count)
                    total = tonumber(power) * count + total
                end
            end
        end
    end
    return tostring(math.floor(total))
end

function PveLevelStartView:gridAtIndex(table, idx)
    if idx > #self.m_data then 
        return nil
    end
    local data = self.m_data[idx + 1]
    local cell = table:dequeueGrid()
    data.value.itemId = data.value.id
    data.value.rewardAdd = data.value.num
    if (cell) then
        -- cell:setInfo(data)
        cell:refreshCell(data,self.m_listNode)
    else
        cell = Drequire("game.Training.PveBattleResultCell"):create(data)
    end
    return cell 
end

function PveLevelStartView:numberOfCellsInTableView(table)
    return #self.m_data
end

function PveLevelStartView:numberOfCellsInBoxTableView(table)
    return 4
end

function PveLevelStartView:numberOfGridsInCell(multiTable)
    return 1
end

function PveLevelStartView:gridBoxSizeForTable( ... )
    return 150, 150
end

function PveLevelStartView:gridSizeForTable(table)
        return 115, 100
end


return PveLevelStartView