
local BeginnerAllianceTransportView = class(" BeginnerAllianceTransportView", PopupBaseView)
local BeginnerAllianceTransportCell = class(" BeginnerAllianceTransportCell", cc.Layer)

function BeginnerAllianceTransportView:create(cityid,cityInfo)
    local view = BeginnerAllianceTransportView.new()
    Drequire("game.AlliancePlayMethod.territoryView.AllianceTransportView_ui"):create(view, 2)
    if view:initView(cityid, cityInfo) then
        return view
    end
end


function BeginnerAllianceTransportView:initView(cityid,cityInfo)
    
    loadCommonResource(504, true)  
    CCLoadSprite:call("loadDynamicResourceByName", "APlayingMethod_face")

    self.buildArray = {}  
    self.buildArray[tostring(1)] = {} --基础
    self.buildArray[tostring(2)] = {} --高级
    self.cityId = cityid
    self.curTag  =1
    
    self.cityInfo = cityInfo
    for i = 1, 2 do
        self.ui["m_pageBtn"..i]:setEnabled(self.curTag ~= i)
    end

    self:updateTableVeiw()
 
    local function touchHandle(eventType, x, y )
		
		return 
	end
	self.ui.touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.touchLayer:setTouchEnabled(true)
	self.ui.touchLayer:setSwallowsTouches(false)
    
    return true
end


function BeginnerAllianceTransportView:initTableVeiw(isViewSwitch)
    
     if not self.m_tableView then 
        
        local size =    self.ui.m_listNode:getContentSize()
        if not isViewSwitch then 
            size.height =  size.height + 60
            self.ui.m_listNode:setContentSize(size)
            self.ui.m_pLayerColor10:setContentSize(size)
            self.ui.m_listNode:setPositionY(self.ui.m_listNode:getPositionY() - 10)
           -- m_pLayerColor10:setContentSize*()
        end 
        self.m_tableView = cc.TableView:create(size)
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        -- self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    -- self.m_tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
        self.ui.m_listNode:addChild(self.m_tableView)
     end 
        self.m_tableView:reloadData()
end 

function BeginnerAllianceTransportView:tableCellAtIndex(tabView, idx)
	if (idx >= #self.buildArray[tostring(self.curTag)]) then return end
    
    local luaIndex  = idx +1 
	local buildInfo =  self.buildArray[tostring(self.curTag)][luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = BeginnerAllianceTransportCell:create() --默认为0
	end
	cell:updateView(buildInfo,self.cityId)
	return cell
end

function BeginnerAllianceTransportView:numberOfCellsInTableView(tabView)
	return #self.buildArray[tostring(self.curTag)]
end

function BeginnerAllianceTransportView:cellSizeForTable(tabView, idx)
	return 540, 165
end

function BeginnerAllianceTransportView:updateTableVeiw() --这里先实现功能

    local m_allianceResInfo  = self.cityInfo:getProperty("m_allianceResourceTileInfo")
    local type = m_allianceResInfo:getProperty("type")
    
    self.ui.m_pNodeTile:setVisible(false)
    if tonumber(type) < 18 then 
        self.ui.m_pLabelTTF3:setString(getLang("672306"))
        self.buildArray["1"][1] = BeginnerStoryMgr:getDataConfigByType("Alliance_Work_FakePanel_1")[1]
    else 
        self.ui.m_pLabelTTF3:setString(getLang("672234"))
        self.buildArray["1"][1] = BeginnerStoryMgr:getDataConfigByType("Alliance_Work_FakePanel_2")[1]
    end   
    
    if  #self.buildArray["2"] <= 0  and #self.buildArray["1"] <= 0 then  --没有任何资源点
        self.ui.m_pNodeTile:setVisible(true)
        self.ui.m_pLabelTTF3:setString(getLang("115302"))
        
        if tonumber(type) < 18 then 
            self.ui.m_pLabelTile:setString(getLang("672305"))
        else 
            self.ui.m_pLabelTile:setString(getLang("672304"))
        end   
    end 
    
     
    local tempAaid = self.cityInfo:getProperty('m_aArea_id')
    local playerInfo = GlobalData:call("shared"):getProperty('playerInfo')
    local allianceInfo = playerInfo:getProperty('allianceInfo')
    if  tempAaid ~= allianceInfo:getProperty('uid') then
        self.ui.m_pLabelTile:setString(getLang("672308"))
    end
     
    local isViewSwitch = true 
    if #self.buildArray["2"] <= 0 then 
        self.ui.switchNode:setVisible(false)
        isViewSwitch = false 
        self.ui.listBg:setScaleY(1.1)
        self.ui.listBg:setPositionY(-25)
    else 
        self.ui.switchNode:setVisible(true)
        isViewSwitch = true 
    end 
    if  #self.buildArray["2"] > 0 or  #self.buildArray["1"] > 0 then 
        self.ui.m_pNodeTile:setVisible(false)
        self:initTableVeiw(isViewSwitch)
    end
   
end 

-- function BeginnerAllianceTransportView:closeBeginnerView()
--     self:call("closeSelf")
-- end 

function BeginnerAllianceTransportView:onEnter()
    gNotifierCenter:listen("closeBeginnerView", self.onCloseBtnClick, self) --只用与打开ui时 刷新
end

function BeginnerAllianceTransportView:onExit()
    gNotifierCenter:ignore("closeBeginnerView", self.onCloseBtnClick, self)
end 

-- function BeginnerAllianceTransportView:addLine() 
--     self:call("closeSelf")
-- end 

function BeginnerAllianceTransportView:onCloseBtnClick() 
    self:call("closeSelf")
end 

function BeginnerAllianceTransportView:onClickPage(pSender, event)
    local tag = pSender:getTag()

    self.curTag = tag
    for i = 1, 2 do
        self.ui["m_pageBtn"..i]:setEnabled(self.curTag ~= i)
    end
    
    if self.m_tableView then 
        self.m_tableView:reloadData()
    end
end

function BeginnerAllianceTransportCell:create(params)

    local view = BeginnerAllianceTransportCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"AllianceTransportCell.ccbi",0,nil,true, {"onLink","onButtonGo"})
    if  view:initView() then  return view end 

   
end 

function BeginnerAllianceTransportCell:initView() 
    
    return true
end 

function BeginnerAllianceTransportCell:updateView(buildInfo,resCityId)
    self.buildInfo = buildInfo
    self.resCityId = resCityId


    dump(self.resCityId)
    
    local name = ""
    local pic = ""
    
    LuaScriptGuideController:getInstance():addUI("MineralTransport_INF_1", self.ui.m_pControlButton15)

    self.ui.m_pLabelTTF16:setString(getLang("672239")) --672239=运输
   
    name = getLang(self.buildInfo.name)
    pic = self.buildInfo.icon .. ".png"

    self.ui.m_pMarqueeName:setString(name)
    self.ui.m_pLabelPos:setString(self.buildInfo.pos)

    self.ui.m_pMarqueeEfficiency:setString(getLang(self.buildInfo.des1))
    self.ui.m_pMarqueeLine:setString(getLang(self.buildInfo.des2))

    local spr    = CCLoadSprite:call("createSprite", pic)
  
    self.ui.m_pNodePic:removeAllChildren()
    spr:setScale(0.3)
    self.ui.m_pNodePic:addChild(spr)

end 

function BeginnerAllianceTransportCell:onLink() 
    Dprint("onLink") 
    local data = {}
    data.src = self.resCityId
    data.dst = self.buildInfo.index
    if BeginnerStoryMgr:doAction(6, data) then 
        gNotifierCenter:trigger( "closeBeginnerView" )

        LuaScriptGuideController:getInstance():setServerDataWithCode("dy_NewGuide_WorkFinish", 1)
        LuaScriptGuideController:getInstance():push("Msg_NewGuide_FocusBoss")
    end
end 

return BeginnerAllianceTransportView

