

local  AllianceTransportView = class(" AllianceTransportView", PopupBaseView)
local  AllianceTransportCell = class(" AllianceTransportView", cc.Layer)

local  ATCtl = require("game.AlliancePlayMethod.territoryView.AllianceTransportCtl").getInstance()
function AllianceTransportView:create(cityId,cityInfo)
    local view = AllianceTransportView.new()
    Drequire("game.AlliancePlayMethod.territoryView.AllianceTransportView_ui"):create(view, 2)
    if view:initView(cityId,cityInfo) then
        return view
    end
end

function AllianceTransportView:initView(cityId,cityInfo) -- 
    
    loadCommonResource(504, true)  
    CCLoadSprite:call("loadDynamicResourceByName", "APlayingMethod_face")

    self.buildArray = {}  
    self.buildArray[tostring(1)] = {} --基础
    self.buildArray[tostring(2)] = {} --高级
    self.cityId = cityId
    self.curTag  =1
    
    self.cityInfo = cityInfo
    for i = 1, 2 do
        self.ui["m_pageBtn"..i]:setEnabled(self.curTag ~= i)
    end

 
    local function touchHandle(eventType, x, y )
		
		return 
	end
	self.ui.touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.touchLayer:setTouchEnabled(true)
	self.ui.touchLayer:setSwallowsTouches(false)
    
    return true
end


function AllianceTransportView:initTableVeiw(isViewSwitch)
    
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

function AllianceTransportView:tableCellAtIndex(tabView, idx)
	if (idx >= #self.buildArray[tostring(self.curTag)]) then return end
    
    local luaIndex  = idx +1 
	local buildInfo =  self.buildArray[tostring(self.curTag)][luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = AllianceTransportCell:create() --默认为0
	end
	cell:updateView(buildInfo,self.cityId)
	return cell
end

function AllianceTransportView:numberOfCellsInTableView(tabView)
	return #self.buildArray[tostring(self.curTag)]
end

function AllianceTransportView:cellSizeForTable(tabView, idx)
	return 540, 165
end

function AllianceTransportView:updateTableVeiw(tbl) --这里先实现功能

    if tbl.territoryArr then 

        for _, v  in pairs(tbl.territoryArr) do 
            
            if tonumber(v.level) > 1 or v.type == tostring(WorldCityType.TERRITORY_NEVERLAND_RANCH) then 
                self.buildArray["2"][#self.buildArray["2"] + 1] = v
            else 
                self.buildArray["1"][#self.buildArray["1"] + 1] = v
            end 
        end 
    --    self.buildArray = tbl.territoryArr
        local m_allianceResInfo  = self.cityInfo:getProperty("m_allianceResourceTileInfo")
        local  type = m_allianceResInfo:getProperty("type")
        
        self.ui.m_pNodeTile:setVisible(false)
        if tonumber(type) < 18 then 
            self.ui.m_pLabelTTF3:setString(getLang("672306"))
            
        else 
            self.ui.m_pLabelTTF3:setString(getLang("672234"))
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
   
end 
function AllianceTransportView:msgErrorCallBack(tbl)

    self.ui.m_pNodeTile:setVisible(true)
    self.ui.m_pLabelTile:setString(getLang(tbl.errorCode))
end 

function AllianceTransportView:onEnter()
    gNotifierCenter:listen(ATCtl.ATEventKey.CollectInfo, self.updateTableVeiw, self) --只用与打开ui时 刷新
    gNotifierCenter:listen(ATCtl.ATEventKey.addLine, self.addLine, self) --只用与打开ui时 刷新
    gNotifierCenter:listen("msgErrorCallBack", self.msgErrorCallBack, self) --只用与打开ui时 刷新
    ATCtl:requestAllianceCollectInfo( self.cityId )
end 

function AllianceTransportView:onExit()
    gNotifierCenter:ignore(ATCtl.ATEventKey.CollectInfo, self.updateTableVeiw, self)
    gNotifierCenter:ignore(ATCtl.ATEventKey.addLine, self.addLine, self) --只用与打开ui时 刷新
    gNotifierCenter:ignore("msgErrorCallBack", self.msgErrorCallBack, self) --只用与打开ui时 刷新
end 

function AllianceTransportView:addLine() 
    self:call("closeSelf")
end 

function AllianceTransportView:onCloseBtnClick() 
    self:call("closeSelf")
end 

function AllianceTransportView:onClickPage(pSender, event)
    local tag = pSender:getTag()

    self.curTag = tag
    for i = 1, 2 do
        self.ui["m_pageBtn"..i]:setEnabled(self.curTag ~= i)
    end
    
    if   self.m_tableView then 
        self.m_tableView:reloadData()
    end
end
-- local point = WorldController:call("getPointByIndex", pointId)
-- local dst = WorldController:call("getViewPointByTilePoint", point)
function AllianceTransportCell:create(params)

    local view = AllianceTransportCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"AllianceTransportCell.ccbi",0,nil,true, {"onLink","onButtonGo"})
    if  view:initView() then  return view end 

   
end 

function AllianceTransportCell:initView() 
    
    return true
end 

function AllianceTransportCell:getBuildName(level)
    
    local name = ""
    if level == 2 then 
        name = getLang("672220")
    elseif level == 3 then 
        name = getLang("672221")
    else 
        name = getLang("672219")
    end 

    return name 
end 
function AllianceTransportCell:updateView(buildInfo,resCityId)
    self.buildInfo = buildInfo
    self.resCityId = resCityId
    
    local name = ""
    local pic = ""
    -- ,TERRITORY_RESOURECE_BUILD = 222 --222 联盟资源建筑点 - 村庄 1格
    
    LuaScriptGuideController:getInstance():addUI("MineralTransport_INF_1", self.ui.m_pControlButton15)

    if self.buildInfo.active == "1" then 
        if self.buildInfo.collected == "1" then 
            self.ui.m_pLabelTTF16:setString(getLang("41576052"))
         else 
             self.ui.m_pLabelTTF16:setString(getLang("672239"))
         end 
    else 
        self.ui.m_pLabelTTF16:setString(getLang("115309"))
    end 
   
    -- ,TERRITORY_RESOURECE_STONE = 224 --石料场
    if   self.buildInfo.type == tostring(WorldCityType.TERRITORY_RESOURECE_BUILD)  then 
        name = self:getBuildName(tonumber(self.buildInfo.level))
        pic  =  "alliance_transport_build" .. self.buildInfo.level .. ".png"
    elseif self.buildInfo.type == tostring(WorldCityType.TERRITORY_RESOURECE_STONE)  then 
        name = getLang("672243")
        pic = "territory_stone.png"
    elseif self.buildInfo.type == tostring(WorldCityType.TERRITORY_NEVERLAND_RANCH)  then 
        name = getLang("52660662")
        pic = "territory_neverland_ranch.png"
    end 

    self.ui.m_pMarqueeName:setString(name)
    local point = WorldController:call("getPointByIndex", tonumber(self.buildInfo.pointId))
    local pos = string.format("(X:%d,Y:%d)", point.x, point.y)
    self.ui.m_pLabelPos:setString(pos)

    local rate = tonumber(self.buildInfo.collectRate)*100/1000
    self.ui.m_pMarqueeEfficiency:setString(getLang("672237")..rate.."%")
    self.ui.m_pMarqueeLine:setString(getLang("672238")..self.buildInfo.lineNum.."/"..self.buildInfo.lineMaxNum)
   -- self.ui.m_pLabelTTF16:setString(getLang("672239"))

   -- local under = CCLoadSprite:createSprite(picName)
    local spr    = CCLoadSprite:call("createSprite", pic)
  
    self.ui.m_pNodePic:removeAllChildren()
    spr:setScale(0.3)
    if self.buildInfo.type == tostring(WorldCityType.TERRITORY_NEVERLAND_RANCH)  then 
        spr:setScale(0.2)
    else 
        spr:setScale(0.3)
    end 
    self.ui.m_pNodePic:addChild(spr)

end 
function AllianceTransportCell:onLink() 
    Dprint("onLink") 

    if BeginnerStoryMgr:isInBeginnerStory() then 
        local data = {}
        data.src = self.resCityId
        data.dst = self.buildInfo.pointId
        BeginnerStoryMgr:doAction(6, data)
        return
    end
    
    if self.buildInfo.active == "1" and self.buildInfo.collected ~= "1" then 
        ATCtl:requestAllianceCollectAdd(self.resCityId,self.buildInfo.pointId)
        gNotifierCenter:trigger(ATCtl.ATEventKey.addLine)
        
    end 

   
end 

function AllianceTransportCell:onButtonGo()
  
   
    local point = WorldController:call("getPointByIndex", tonumber(self.buildInfo.pointId))
    WorldMapView:call("gotoTilePoint", point)
    gNotifierCenter:trigger(ATCtl.ATEventKey.addLine)
   

end 
return  AllianceTransportView