
local PveHeroSelectView = class("PveHeroSelectView", 
	function() 
		return PopupBaseView:create() 
	end
)

PveHeroSelectView.__index = PveHeroSelectView

function PveHeroSelectView:create(index)
	MyPrint("-------call PveHeroSelectView:create -----")
	local view = PveHeroSelectView.new()
    Drequire("game.Training.PveHeroSelectView_ui"):create(view,1)
	if view:initBase(index) == true then
		return view
	end
	return nilcreatePveMapOver
end

function PveHeroSelectView:initBase(index) 
    if self:init(true, 0) == false then
        return false    
    end
    CCLoadSprite:call("loadDynamicResourceByName", "newHero")

    self:setIsHDPanel(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 3, true)
  
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.ui.m_titleLabel:setString(_lang_1("4502013",tostring(0)))
    self.ui.m_desLabel2:setString(tostring(0) .. "/5")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("105260")) 

    --self.ui.m_desLabel2:setString(_lang_1("4502049",PveDataController:getInstance().baseLeadLimit))
    --self.ui.m_desLabel3:setString(_lang_1("4502051",PveDataController:getInstance().baseLeadLimit))
    self:autoSelect()
    self:refreshListViewDown()
    --self.ui.m_okButton:setEnabled(false)
    self:refresh()
    self.ui.m_okButton:setTitleForState(getLang("105260"),cc.CONTROL_STATE_DISABLED)
    --self.ui.m_titleLabel:setString(_lang("4502013"))
    
    return true
end

function PveHeroSelectView:autoSelect(  )
    self.heroData = {}
    local heroTable = HeroManager.getHeroInfo()

    if heroTable == nil then
        return 
    end
    local i = 1
    for k,v in pairs(heroTable) do
        if v ~= nil and v.id ~= nil  then
            local leadForce = PveDataController:getInstance():getHeroLeadForce(v.id)
            if tonumber(leadForce)  > 0 then
                self.heroData[i] = v
                self.heroData[i].leadForce = leadForce
                i = i + 1
            end
        end
    end
    table.sort(self.heroData,function (a,b)
        return tonumber(a.level) > tonumber(b.level)
    end)
    local heros = PveController:getInstance():getSelectedHeroInOrder()

    if heros == nil or #heros == 0 then
        for i = 1, 5 do 
            if #self.heroData >= i then
                PveController:getInstance():setHeroSelect(self.heroData[i].id)
            end
        end
    end
end

function PveHeroSelectView:onEnter( ... )
    -- UIComponent:call("showPopupView", 4)

    registerScriptObserver(self, self.heroSelectChange, "heroSelectChange")
    
    self:refreshSelectTableList()
end

function PveHeroSelectView:onExit( ... )
    unregisterScriptObserver(self,"heroSelectChange")
end

function PveHeroSelectView:heroSelectChange()
    self:refreshSelectTableList()
end

-- 已选中英雄列表
function PveHeroSelectView:refreshSelectTableList()
    --Dprint("@@ refreshSelectTableList")
    local showList = {}
    for i = 1, 6 do
        table.insert(showList, {id = -1})
    end

    local heros = PveController:getInstance():getSelectedHeroInOrder()
    if heros then
        for i, v in pairs(heros) do
            showList[i].id = v
        end
    end


    self.ui:setTableViewDataSource("m_listTableView1", showList)
end

function PveHeroSelectView:refreshListup( ... )

end

function PveHeroSelectView:refreshListViewDown(  )
    local PveController = require("game.Training.PveController")
    local PveDataController = require("game.Training.PveDataController")---hero

    local HeroManager = require("game.hero.HeroManager")
    local heroTable = HeroManager.getHeroInfo()

    if heroTable == nil then
        return nil
    end


    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    local list_size = self.ui.m_listNode2:getContentSize()
    self.m_tabView = require("game.utility.TableViewMultiCol").new(list_size)
    self.m_tabView:setDelegate(delegate)
    self.m_tabView:setDirection(kCCScrollViewDirectionVertical)
    self.m_tabView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.ui.m_listNode2:addChild(self.m_tabView)
    self.m_tabView:reloadData()
    self.m_tabView:setPosition(cc.p(0, 0))
end

function PveHeroSelectView:refresh(  )
    local PveController = require("game.Training.PveController")
    local PveDataController = require("game.Training.PveDataController")

    local heros = PveController:getInstance():getSelectedHero()
    local addNum = 0
    local count = 0
    for k , v in pairs(heros) do
        id = k 
        local leadForce = PveDataController:getInstance():getHeroLeadForce(id)
        MyPrint("id ",id,"leadForce =",leadForce)
        addNum = addNum + tonumber(leadForce)
        count  = count + 1
    end
    local total = tonumber(PveDataController:getInstance().baseLeadLimit) + tonumber(addNum)

    --self.ui.m_desLabel3:setString(_lang_1("4502051",tostring(total)))
    self.ui.m_titleLabel:setString(_lang_1("4502013",tostring(count)))
    self.ui.m_desLabel2:setString(tostring(count) .. "/5")
    if count > 0 then 
        self.ui.m_okButton:setEnabled(true)
    elseif count == 0 then 
        self.ui.m_okButton:setEnabled(false)
    end
end

function PveHeroSelectView:gridAtIndex(table, idx)
    if idx >= #self.heroData then 
        return nil
    end
    local data  = self.heroData[idx + 1]
    local cell = Drequire("game.Training.PveHeroCardCell"):create(data,TYPE_FOR_SELECT,self)
    return cell
end

function PveHeroSelectView:numberOfCellsInTableView(table)
    return 6
end

function PveHeroSelectView:numberOfCellsInBoxTableView(table)
    return #self.heroData / 3
end

function PveHeroSelectView:numberOfGridsInCell(multiTable)
    return 3
end

function PveHeroSelectView:gridBoxSizeForTable( ... )
    return 150, 150
end

function PveHeroSelectView:gridSizeForTable(table)
    return 180, 240
end

function PveHeroSelectView:initTouch( ... )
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

function PveHeroSelectView:onTouchBegan(x, y)
    if touchInside(self.m_icon, x, y) then 
        return true
    end
    return false
end

function PveHeroSelectView:onTouchMoved(x, y)
end

function PveHeroSelectView:onTouchEnded(x, y)
  
end

function PveHeroSelectView:onHelpButtonClick( ... )
    LuaController:call("showFAQ","45289")
end

function PveHeroSelectView:onBackClick( )
    PopupViewController:call("removePopupView",self)
    PopupViewController:call("goBackPopupView")
end
function PveHeroSelectView:onOkButtonClick( ... )
    CCSafeNotificationCenter:postNotification("MsgResetTittle")
    local PveController = require("game.Training.PveController")
    local PveDataController = require("game.Training.PveDataController")

    local heros = PveController:getInstance():getSelectedHero()
    if heros == nil then
        -- PopupViewController:call("goBackPopupView")
        -- PopupViewController:call("removePopupView",self)
        return
    end

    --dump(heros,"PveHeroSelectView")
    local tmpheros = ""
    local splitsign = ""
    for k,v in pairs(heros) do 
        if tmpheros ~= "" then 
            tmpheros = string.format("%s;%s",tmpheros,k)
        else
            tmpheros = k
        end
    end

    GameController:call("getInstance"):call("showWaitInterface")

    local cmd = Drequire("game.Training.command.PveSelectHeroCmd"):create(tmpheros, function(tbl)
        GameController:call("getInstance"):call("removeWaitInterface")

        PveDataController:getInstance().m_queueArray = tbl.queueArray
        PveController.getInstance():clearSelectList() --选好英雄之后 UI 把记录的选择英雄 清空
        CCSafeNotificationCenter:postNotification("PveHeroView_SelectHeroUpdate")
        PopupViewController:call("removePopupView",self)
    end,
    function(tbl)
        GameController:call("getInstance"):call("removeWaitInterface")
    end)
    cmd:sendAndRelease()

end
return PveHeroSelectView