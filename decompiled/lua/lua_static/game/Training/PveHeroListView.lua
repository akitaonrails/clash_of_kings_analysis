
local PveHeroListView = class("PveHeroListView", 
	function() 
		return PopupBaseView:create() 
	end
)

PveHeroListView.__index = PveHeroListView


function PveHeroListView:create(index)
	MyPrint("-------call PveHeroListView:create -----")
	local view = PveHeroListView.new()
	if view:initBase(index) == true then
		return view
	end
	return nil
end

function PveHeroListView:initBase() 
    if self:init(true, 0) == false then
        return false    
    end
        
    local winSize = cc.Director:getInstance():getIFWinSize()
        -- self.winSize = CCSize()
    self:setContentSize(winSize)
    self:setIsHDPanel(true)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero")
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 3, true)
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/PveHeroListView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveHeroListView loadccb error")
        return false
    end
    MyPrint("PveHeroListView:initBase")
    self:addChild(nodeccb)
    self:initTouch()
    self:refreshListViewDown()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    if  CCCommonUtilsForLua:isIosAndroidPad() then 
        self:setScale(2.4)
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_titleLabel:setString(getLang("4502010"))
    CCCommonUtilsForLua:setButtonTitle(self.m_okButton, getLang("105260")) 
    return true
end

function PveHeroListView:onEnter( ... )
    -- body
end

function PveHeroListView:onExit( ... )
    -- body
end

function PveHeroListView:refreshListup( ... )

end

function PveHeroListView:refreshListViewDown(  )
    local PveDataController = require("game.Training.PveDataController")
    local queueArray = PveDataController:getInstance().m_queueArray
    local isInEndlessView = PveDataController:getInstance():isInEndlessView()
    --local queueLimit = PveDataController:getInstance().queueLimit
    --dump(queueLimit,"PveHeroListView queueLimit")
    self.m_titleLabel:setString(getLang("4502013"))
    local HeroManager = require("game.hero.HeroManager")
    local heroTable = HeroManager.getHeroInfo()
    self.heroData = {}
    if heroTable == nil then
        return nil
    end
    local i = 1
    for k,v in pairs(heroTable) do
        if v ~= nil then
            if v.obtain 
            and ((v.state ~= HeroState.Captured and v.state ~= HeroState.Dead) 
                or isInEndlessView) then
                for kk,vv in pairs(queueArray) do 
                    if vv.generalId == v.id then
                        self.heroData[i] = v
                        local keyForce = string.format("forceNumMax_%d", vv.queueId )
                        --if queueLimit[keyForce] ~= nil then
                        --   self.heroData[i].troopMax = queueLimit[keyForce]
                        --end
                        i = i + 1
                    end
                end
             
            end
        end
    end
    dump(self.heroData,"herodata")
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

function PveHeroListView:gridAtIndex(table, idx)
    if idx >= #self.heroData then 
        return nil
    end
    local data  = self.heroData[idx + 1]
    local cell = Drequire("game.Training.PveHeroListCell"):create(data)
    return cell
end

function PveHeroListView:numberOfCellsInTableView(table)
    local num = 6
    local PveDataController = require("game.Training.PveDataController")
    local isInEndlessView = PveDataController:getInstance():isInEndlessView()
    if isInEndlessView then
        num = #self.heroData
    end
    return num
end

function PveHeroListView:numberOfCellsInBoxTableView(table)
    return #self.heroData / 3
end

function PveHeroListView:numberOfGridsInCell(multiTable)
    return 1
end

function PveHeroListView:gridBoxSizeForTable( ... )
    return 150, 150
end

function PveHeroListView:gridSizeForTable(table)
        return 574, 138
end

function PveHeroListView:initTouch( ... )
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

function PveHeroListView:onTouchBegan(x, y)
    if touchInside(self.m_bg, x, y) then 
        return false
    end
    return true
end

function PveHeroListView:onTouchMoved(x, y)
end

function PveHeroListView:onTouchEnded(x, y)
    PopupViewController:call("removePopupView",self)
end


return PveHeroListView