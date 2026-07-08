local SkyOptionBuildListView = class("SkyOptionBuildListView", function()
    return PopupBaseView:create()
end
)

local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
SkyOptionBuildListView.__index = SkyOptionBuildListView
------------------------------------------ SkyOptionBuildListView Start --------------------------------------------
function SkyOptionBuildListView:create(luaMap)
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face")
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face5")
    CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")	
    local view = SkyOptionBuildListView.new()
    Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyOptionBuildListView_ui"):create(view, 5)
    if view:initView(luaMap) == false then
        return nil
    end
    return view
end

function SkyOptionBuildListView:initView(luaMap)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self.luaMap = luaMap
    self.isReActive = luaMap.isReActive or false 
    self.m_campCtrl = SBFCampCtrl.getInstance()
    self.ui.m_titleTxt:setString(getLang("380122"))

    self.ui.m_tips:setString(getLang("52661198")..self.m_campCtrl.m_currencyNum)
    self.ui.m_cityValueIcon:setPosition(self.ui.m_tips:getPositionX() - self.ui.m_tips:getContentSize().width/2,self.ui.m_tips:getPositionY())
    return true
end

function SkyOptionBuildListView:onEnter()
    dump("SkyOptionBuildListView:onEnter")
 
    gNotifierCenter:listen("sky_war_optionBuildData", self.refreshData, self) 
    skyController:requestOptionBuildData()
end

function SkyOptionBuildListView:onExit()
    dump("SkyOptionBuildListView:onExit")
    gNotifierCenter:ignore("sky_war_optionBuildData", self.refreshData, self) 
end




function SkyOptionBuildListView:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_nodeList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 


function SkyOptionBuildListView:cellSizeForTable(tab, idx)
    return 620,184
end 

function SkyOptionBuildListView:tableCellAtIndex(tab, idx)
	if idx >= #self.m_sourceObj then return end
    local luaIndex  = idx +1 
	local itemData =  self.m_sourceObj[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell =  Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyOptionBuildListCell"):create(self)
	end
	cell:refreshCell(itemData,luaIndex)
	return cell
end 

function SkyOptionBuildListView:numberOfCellsInTableView()
    return #self.m_sourceObj
end 

function SkyOptionBuildListView:refreshData(tbl)
     
    Dprint("SkyOptionBuildListView:refreshData",tbl)
     self.m_sourceObj = {}
     self.m_campCtrl.m_currencyNum = tonumber(tbl.campCurrency)  or 0
      self.ui.m_tips:setString(getLang("52661198")..self.m_campCtrl.m_currencyNum)
    for  k,v in pairs(tbl.buildArr) do 
        
        local config  =  skyController:getSkySelecttableBuildData(v.optionId)
        
        if config.select == "1" then 
             local data = {} 
            data.buildInfo = v
            data.index = self.luaMap.index
            data.sky_build_id  = self.luaMap.sky_build_id
            self.m_sourceObj[#self.m_sourceObj + 1] = data
        end 
       
    end 
    
    self:initTableView()
   -- self.ui:setTableViewDataSource("m_listTableView", self.m_sourceObj)
end

function SkyOptionBuildListView:onTouchBegan(x, y)
    -- if not touchInside(self.ui.m_touchNode, x, y) then
    --     self:call("closeSelf")
    -- end
    return true
    
end

function SkyOptionBuildListView:onTouchMoved(x, y)
end

function SkyOptionBuildListView:onTouchEnded(x, y)
end

function SkyOptionBuildListView:onReturnButtonClick(  )
    self:call("closeSelf")
end


function SkyOptionBuildListView:onHelpClick()
   local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang("380121"),{textColor=cc.c3b(184,172,132),ccb="SBFSkyBattleStageIllustrateNew.ccb"})
    PopupViewController:addPopupView(view)
end


return SkyOptionBuildListView
