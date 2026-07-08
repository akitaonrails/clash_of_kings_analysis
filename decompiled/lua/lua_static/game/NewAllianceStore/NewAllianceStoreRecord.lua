

local  NewAllianceStoreRecord = class(" NewAllianceStoreRecord", PopupBaseView)
local  NAStoreRecordCell = class(" NAStoreRecordCell", cc.Layer) --运输线
local  AllianceStoreCtl  = require("game.NewAllianceStore.NewAllianceStoreCtl").getInstance()
function NewAllianceStoreRecord:create(params)
    local view = NewAllianceStoreRecord.new()
    Drequire("game.NewAllianceStore.NewAllianceStoreRecord_ui"):create(view, 2)
    if view:initView(params) then
        return view
    end
end

function NewAllianceStoreRecord:initView(params) --
     
    CCLoadSprite:call("loadDynamicResourceByName", "NewAStore_face")
    CCLoadSprite:call("loadDynamicResourceByName", "APlayingMethod_face")
 
    self.storeRecords = {} 
    self.rushNum = AllianceStoreCtl.pageCount
    self.indexStar  = 0
    self.indexEnd = self:getEndIndex()
    self.isUpdate = true 
    self.viewIndex = 0
    self:initTableVeiw()
    return true
end



function NewAllianceStoreRecord:initTableVeiw(tbl)

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW) 
       -- self.m_tableView:registerScriptHandler(function(tab) self:scrollViewDidScorll(tab) end,cc.SCROLLVIEW_SCRIPT_SCROLL)
        self.ui.m_listNode:addChild(self.m_tableView)
    end 
	--self.m_tableView:reloadData()
end 



function NewAllianceStoreRecord:tableCellAtIndex(tabView, idx)
	if (idx >= #self.storeRecords) then return end
    
    local luaIndex  = idx +1 
	local record =  self.storeRecords[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = NAStoreRecordCell:create() --默认为0
	end
	cell:updateView(record)
	return cell
end

function NewAllianceStoreRecord:numberOfCellsInTableView(tabView)
	return #self.storeRecords
end

function NewAllianceStoreRecord:cellSizeForTable(tabView, idx)
	return 540, 40
end

function NewAllianceStoreRecord:updateTableVeiw(tbl) --这里要分倆数组，并插入 先不做 高级稍后添加 
     

    Dprint("NewAllianceStoreRecord updateTableVeiw")
     
    local endIndex =  #self.storeRecords
     

    self.maxNums = tonumber(tbl.maxCount) or 0
    
    if   #self.storeRecords > 0 and   self.storeRecords[#self.storeRecords].type == 2 then 
        table.remove(self.storeRecords,#self.storeRecords)
    end 

    if tbl.buyList then 
        
      
        for  index  = 1,#tbl.buyList do 
            tbl.buyList[index].type = 1
            self.storeRecords[#self.storeRecords + 1] = tbl.buyList[index]
        end 
        
    end 
    
    if #self.storeRecords < self.maxNums then 

        local  params = {}
        params.type = 2
        self.storeRecords[#self.storeRecords + 1] = params
    end 

    if #self.storeRecords > 0 then 
        --
       
		
        local height =  #self.storeRecords * 40 
        
        local tableHeight = self.m_tableView:getContentSize().height
        
        self:updateContent()
        -- if self.viewIndex > 0 and   height > tableHeight then 
        --     self._contentOffset = self.m_tableView:getContentOffset()
        --     self.m_tableView:reloadData()
        --     self.m_tableView:setContentOffset(ccp(0, self._contentOffset))
        -- else 
        --     self.m_tableView:reloadData()
        -- end 
        -- local newMinOffsetY = self.m_tableView:minContainerOffset().y
        -- self.m_tableView:setContentOffset(ccp(0, newMinOffsetY - curMinOffsetY))
        -- self.m_tableView:setContentOffsetInDuration(ccp(0, newMinOffsetY - curMinOffsetY + 200), 0.5)
    end 
    -- if  endIndex >0 and  #self.storeRecords  > endIndex then  --调整坐标
     
	   
    -- end 
    -- self.netInfo = tbl
    -- if tbl.collectArr then 
    --     self:updataArray(tbl.collectArr) --这里
    --     --self:initTableVeiw()
    -- end 
    
    -- self.ui.m_pMarqueeEfficiency:setString(getLang("672237")..self.netInfo.collectRate)

    -- self:updateCutDown()
    -- self:updateProgress()
    -- self:initTableVeiw()
end 

function NewAllianceStoreRecord:updateContent()
    local oldOffset = self.m_tableView:getContentOffset()
    local oldContent = self.m_tableView:getContentSize()
    self.m_tableView:reloadData()
    local newContent = self.m_tableView:getContentSize()
    local newOffset = ccp(oldOffset.x, oldOffset.y - (newContent.height - oldContent.height))
    
    local maxOffset = self.m_tableView:maxContainerOffset()
    local minOffset = self.m_tableView:minContainerOffset()
    if newOffset.y > maxOffset.y then newOffset.y = maxOffset.y end
    if newOffset.y < minOffset.y then newOffset.y = minOffset.y end
    self.m_tableView:setContentOffset(newOffset)
end

function NewAllianceStoreRecord:getStarIndex() --初始化不能用
    return  self.indexStar + self.rushNum
end 

function NewAllianceStoreRecord:getEndIndex()
    return self.indexStar + self.rushNum - 1
end 
 
function NewAllianceStoreRecord:rushTableVeiw()
    self.indexStar = self.indexEnd + 1 
    self.viewIndex = self.indexStar
    self.indexEnd =  math.min(self:getEndIndex() ,self.maxNums - 1)  

    if  self.indexStar <= self.maxNums then 
        AllianceStoreCtl:requestStoreRecord(self.indexStar,self.indexEnd)
    end 
  
end 
function NewAllianceStoreRecord:onEnter()
      gNotifierCenter:listen("NewAllianceStoreRecord_update", self.updateTableVeiw, self) --只用与打开ui时 刷新
      gNotifierCenter:listen("NewAllianceStoreRecord_rush", self.rushTableVeiw, self)

      
      AllianceStoreCtl:requestStoreRecord(self.indexStar,self.indexEnd)
    --AllianceStoreCtl:requestStoreRecord(30,36)
end 

function NewAllianceStoreRecord:onExit()
     gNotifierCenter:ignore("NewAllianceStoreRecord_update", self.updateTableVeiw, self)
     gNotifierCenter:ignore("NewAllianceStoreRecord_rush", self.rushTableVeiw, self)
end                                                                                                                                                                                                                                                                                                                                                                                                                                       

function NewAllianceStoreRecord:onCloseBtnClick() 
    self:call("closeSelf")
end 

function NAStoreRecordCell:create(params)
    local view = NAStoreRecordCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NAStoreRecordCell.ccbi",0,nil,true,{"onButtonRush"})
    if  view:initView() then  return view end 
end 

function NAStoreRecordCell:initView() 
    
    return true
end 

function NAStoreRecordCell:onButtonRush() 
    
    gNotifierCenter:trigger("NewAllianceStoreRecord_rush") --购买记录
end 



-- string timestr = "";
-- int timedt = 0;
-- if(dt>=24*60*60){
--     timedt =dt/(24*60*60);
--     timestr = CC_ITOA(timedt);
--     timestr.append(_lang("105592"));
-- }else if(dt>=60*60){
--     timedt =dt/(60*60);
--     timestr = CC_ITOA(timedt);
--     timestr.append(_lang("105591"));
-- }else if(dt>=60){
--     timedt =dt/60;
--     timestr = CC_ITOA(timedt);
--     timestr.append(_lang("105590"));
-- }else{
--     timestr ="1";
--     timestr.append(_lang("105590"));
-- }
-- timestr.append(" ");
-- timestr.append(_lang("105593"));
-- this->m_timeTxt->setString(timestr);

function NAStoreRecordCell:setBuyTimes(createTime)

        local dt = getTimeStamp() - tonumber(createTime)/1000
		local timeStr = ""
		local timedt = 0
		if dt >= 24 * 60 * 60 then
			timedt = dt / (24 * 60 * 60)
			timeStr = tostring(math.floor(timedt)) .. getLang("105592")
		elseif dt >= 60 * 60 then
			timedt = dt / (60 * 60)
			timeStr = tostring(math.floor(timedt)) .. getLang("105591")
		elseif dt >= 60 then
			timedt = dt/60
			timeStr = tostring(math.floor(timedt)) .. getLang("105590")
		else
			timeStr = "1" .. getLang("105590")
		end
		timeStr = timeStr .. " " .. getLang("105593")
		self.ui.m_pLabelTime:setString(timeStr)
end 



function NAStoreRecordCell:getItemName(itemId,itemType)

    local createDataItemType = 0
    local name = ""
    if tonumber(itemType)  == 2 then
        createDataItemType = 1
    elseif tonumber(itemType) == 3 then
        createDataItemType = 2
    end
    if createDataItemType == 1 then
         name = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "name")
       
       
    elseif createDataItemType == 2 then
         name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemId), "name"))
       
    else
         toolInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
        if toolInfo then
             name = toolInfo:call("getName")
        end
    end

    return name
end 
function NAStoreRecordCell:updateView(data)
    self.config = data
    
    if data.type == 2 then 
        self.ui.m_pNodeTittle:setVisible(false)
        self.ui.m_pNodeRush:setVisible(true)
        self.ui.m_pLabelTTF4:setString(getLang("102105"))
    elseif  data.type == 1 then 
        local playerName = data.name 
        local itemId = data.itemId
        local itemType =  data.type 
        local num = data.itemCount
        local createTime = data.createTime
        --115591
        local itemName = string.format("(%sx%s)",self:getItemName(itemId,itemType),AllianceStoreCtl.storeRecordMap[data.itemId]) 
        self.ui.m_pLabelRecord:setString(getLang("115591",playerName,num,itemName))
        self:setBuyTimes(createTime)
        self.ui.m_pNodeRush:setVisible(false)
        self.ui.m_pNodeTittle:setVisible(true)
    end 
    
end 

return  NewAllianceStoreRecord