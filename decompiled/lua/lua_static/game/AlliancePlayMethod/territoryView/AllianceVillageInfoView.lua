

local  AllianceVillageInfoView = class(" AllianceVillageInfoView", PopupBaseView)
local  TransportLineCell = class(" TransportLineCell", cc.Layer) --运输线

local  ATCtl = require("game.AlliancePlayMethod.territoryView.AllianceTransportCtl").getInstance()


--为排序使用 
local resTypeAndName = {
    {AllianceResourceType.SAND_STONE,getLang("164038")},
    {AllianceResourceType.DIAMOND_STONE,getLang("164039")},
    {AllianceResourceType.MARBLE,getLang("164040")},
    {AllianceResourceType.GRANITE,getLang("164041")},

    {AllianceResourceType.RANGER_SETTLEMENT,getLang("672245")},
    {AllianceResourceType.FORGE_SETTLEMENT,getLang("672246")},
    {AllianceResourceType.TAMER_SETTLEMENT,getLang("672247")},
    {AllianceResourceType.SAVANT_SETTLEMENT,getLang("672248")},
    {AllianceResourceType.DISCIPLE_SETTLEMENT,getLang("672249")},
    {AllianceResourceType.EVANGEL_SETTLEMENT,getLang("672250")},
    {AllianceResourceType.ALCHEMY_SETTLEMENT,getLang("672251")},
}

function AllianceVillageInfoView:create(params)
    local view = AllianceVillageInfoView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "APlayingMethod_face")
    Drequire("game.AlliancePlayMethod.territoryView.AllianceVillageInfoView_ui"):create(view, 2)
    if view:initView(params) then
        return view
    end
end

function AllianceVillageInfoView:initView(params) --
     
    
    
    local info = WorldController:call("getCityInfoByIndex", params.cityIndex)
    self.m_villageInfo  = info:getProperty("m_allianceVillageInfo")
    local  level = tonumber(self.m_villageInfo:getProperty("buildingLevel"))  
    
    self.buildArray = {}  
    self.cityId = params.cityIndex    
     
    local name = ""
    local pic = ""
    if   params.type == tostring(WorldCityType.TERRITORY_RESOURECE_BUILD)  then 
        name = self:getBuildName(tonumber(level))
        pic  =  "alliance_transport_build" .. level .. ".png"
    elseif params.type == tostring(WorldCityType.TERRITORY_RESOURECE_STONE)  then 
        name =  getLang("672243") 
        pic = "territory_stone.png"
    elseif params.type == tostring(WorldCityType.TERRITORY_NEVERLAND_RANCH)  then 
        name =  getLang("52660662") 
        pic = "territory_neverland_ranch.png"
    end 

    local spr    = CCLoadSprite:call("createSprite", pic)

    if params.type == tostring(WorldCityType.TERRITORY_NEVERLAND_RANCH)  then 
        spr:setScale(0.2)
    else
        spr:setScale(0.35)
    end 
  

    self.ui.m_pNodeImage:addChild(spr)

    self.ui.m_pMarqueeName:setString(name) 

    local point = WorldController:call("getPointByIndex", tonumber(params.cityIndex))
    local pos = string.format("(X:%d,Y:%d)", point.x, point.y)
    self.ui.m_pLabelPos:setString(pos)
    
    self.ui.m_pLabelTTF4:setString(getLang("672240"))
    
    self.oldPos  =   self.ui.progressBlue:getPositionX()
    return true
end

function AllianceVillageInfoView:getBuildName(level)
    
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

function AllianceVillageInfoView:initTableVeiw(tbl)

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        -- self.m_tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
        self.ui.m_listNode:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function AllianceVillageInfoView:tableCellAtIndex(tabView, idx)
	if (idx >= #self.buildArray) then return end
    
    local luaIndex  = idx +1 
	local buildInfo =  self.buildArray[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = TransportLineCell:create() --默认为0
	end
	cell:updateView(buildInfo)
	return cell
end

function AllianceVillageInfoView:numberOfCellsInTableView(tabView)
	return #self.buildArray
end

function AllianceVillageInfoView:cellSizeForTable(tabView, idx)
	return 540, 40
end

function AllianceVillageInfoView:updateTableVeiw(tbl) --这里要分倆数组，并插入 先不做 高级稍后添加 
     
    self.netInfo = tbl
    if tbl.collectArr then 
        self:updataArray(tbl.collectArr) --这里
        --self:initTableVeiw()
    end 
    
    self.ui.m_pMarqueeEfficiency:setString(getLang("672237")..(tonumber(self.netInfo.collectRate)* 100 /1000).."%")

    self:updateCutDown()
    self:updateProgress()
    self:initTableVeiw()
end 

function AllianceVillageInfoView:updataArray(collectArr)
    self.buildArray =  {} 
   
 
    
     local tmpArray = {}
     for _,v in pairs(collectArr)  do 
        if not tmpArray[v.resType] then 
            tmpArray[v.resType] = {}
        end 
        
        table.insert(tmpArray[v.resType],v)
     end 

     
    for   index = 1, #resTypeAndName do 
         
        local v = resTypeAndName[index]
        local resType = tostring(v[1])
        local resName = v[2]
         local resArr = tmpArray[resType]
        if resArr then 
          
           if #resArr > 1 then 
                table.sort(resArr,function(a,b)
                    return tonumber(a.collectSpd) > tonumber(b.collectSpd)
                end 
                )
            end
            
             
            local title = {}
            title.resType = resType
            title.name  = resName
            title.cellType = 1
            table.insert(self.buildArray,title)
            
            for index = 1, #resArr do 
                resArr[index].cellType = 2
                table.insert(self.buildArray,resArr[index])
            end 
        end 
        
    end 

    dump(self.buildArray, "self.buildArray")
    --  if #collectArr == 1
end 
function AllianceVillageInfoView:updateProgress()
    
    local maxPro =  tonumber(self.m_villageInfo:getProperty("buildingCapacityMax")) 
    local  hasCollectVolume =  math.min(tonumber(self.netInfo.hasCollectVolume),maxPro) 
    local  safeRate = tonumber(self.netInfo.safeRate)

    local safePro =  math.min(maxPro * (safeRate/100),hasCollectVolume)  --去最小
    local unsafePro = hasCollectVolume 
    
     self.ui.progressRed:setScaleX(safePro /maxPro)
     self.ui.progressBlue:setScaleX(unsafePro /maxPro)
     
    --  local width = self.ui.progressRed:getContentSize().width * (safePro /maxPro)
    --  self.ui.progressBlue:setPositionX(self.oldPos +  width)
   
     self.ui.m_pLabelProText:setString(hasCollectVolume.."/"..maxPro)
     
end 

function AllianceVillageInfoView:updateCutDown()
     
    self.finishTime =  tonumber(self.netInfo.finishTime) 
    if  self.finishTime  <= 0 then 
        return 
    end 
     
    if self.v_scheduleId then 
        self:closeSchedule()
    end 
    if not self.v_scheduleId  then
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
        self:updateTime()
    end

end 
function AllianceVillageInfoView:updateTime()
 
    self.finishTime = self.finishTime  - 1 

    if self.finishTime <= 0 then
        self.ui.m_pLabelTime:setVisible(false)
        self:closeSchedule()
        return
    end 
    self.ui.m_pLabelTime:setString( CC_SECTOA(self.finishTime))
    
end 
function AllianceVillageInfoView:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end
function AllianceVillageInfoView:updateTableViewByDel()
    ATCtl:requestAllianceBuildInfo( self.cityId ) --从新刷新一下
end 
function AllianceVillageInfoView:onEnter()
     gNotifierCenter:listen(ATCtl.ATEventKey.BuildInfo, self.updateTableVeiw, self) --只用与打开ui时 刷新
     gNotifierCenter:listen(ATCtl.ATEventKey.delLine, self.updateTableViewByDel, self) --只用与打开ui时 刷新
     gNotifierCenter:listen("AllianceVillageInfoViewClose", self.onCloseBtnClick, self)
    ATCtl:requestAllianceBuildInfo( self.cityId )
     
   

end 

function AllianceVillageInfoView:onExit()
    gNotifierCenter:ignore(ATCtl.ATEventKey.BuildInfo, self.updateTableVeiw, self)
    gNotifierCenter:ignore(ATCtl.ATEventKey.delLine, self.updateTableViewByDel, self) 
    gNotifierCenter:ignore("AllianceVillageInfoViewClose", self.onCloseBtnClick, self)
    self:closeSchedule()
end 
function AllianceVillageInfoView:onCloseBtnClick() 
    self:call("closeSelf")
end 


function AllianceVillageInfoView:onButtonGo()
    self:call("closeSelf")
    local point = WorldController:call("getPointByIndex", tonumber(self.cityId))
    WorldMapView:call("gotoTilePoint", point)

end 
function TransportLineCell:create(params)
    local view = TransportLineCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"TransportLineCell.ccbi",0,nil,true, {"onControlDel","onButtonGo"})
    if  view:initView() then  return view end 
end 

function TransportLineCell:initView() 
    
    return true
end 

function TransportLineCell:onControlDel()
    
  
    local text = getLang("672329")
	local function confirmFunc()
        local ATCtl = require("game.AlliancePlayMethod.territoryView.AllianceTransportCtl").getInstance()
         ATCtl:requestAllianceCollectCancel(self.buildInfo.pointId)
    end
	local view = YesNoDialog:show(text, confirmFunc)
    YesNoDialog:showCancelButton(view)
end 
function TransportLineCell:onButtonGo()
    
    if self.buildInfo.cellType == 2 then 
        gNotifierCenter:trigger("AllianceVillageInfoViewClose",tbl)
        local point = WorldController:call("getPointByIndex", tonumber(self.buildInfo.pointId))
        WorldMapView:call("gotoTilePoint", point)
    end 
end 

function TransportLineCell:updateView(data)
    self.buildInfo = data
    

    self.ui.m_pNodeTittle:setVisible(self.buildInfo.cellType == 1)
    self.ui.m_pNodeInfo:setVisible(self.buildInfo.cellType == 2)

    if self.buildInfo.cellType == 1 then 
        self.ui.m_pLabelTTF4:setString(self.buildInfo.name)
    elseif self.buildInfo.cellType == 2 then 
        local point = WorldController:call("getPointByIndex", tonumber(self.buildInfo.pointId))
        local pos = string.format("(X:%d,Y:%d)", point.x, point.y)
        self.ui.m_pLabelPos:setString(pos)
        self.ui.m_pLabelSpeed:setString(getLang("108869",self.buildInfo.collectSpd))
        --m_pNodeImg 点数图片
    end 
    -- self.ui.m_pMarqueeName:setString(self:getBuildName(tonumber(self.buildInfo.level)))
    -- local point = WorldController:call("getPointByIndex", tonumber(self.buildInfo.pointId))
    -- local pos = string.format("(X:%d,Y:%d)", point.x, point.y)
    -- self.ui.m_pLabelPos:setString(pos)
    -- self.ui.m_pMarqueeEfficiency:setString(getLang("672237")..self.buildInfo.collectRate)
    -- self.ui.m_pMarqueeLine:setString(getLang("672238")..self.buildInfo.lineNum)
    -- self.ui.m_pLabelTTF16:setString(getLang("672239"))

    -- local pic  =  "alliance_transport_build" .. self.buildInfo.level .. ".png"
    -- local spr    = CCLoadSprite:call("createSprite", pic)
  
    -- self.ui.m_pNodePic:removeAllChildren()
    -- spr:setScale(0.3)
    -- self.ui.m_pNodePic:addChild(spr)

end 

return  AllianceVillageInfoView