-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能列表-已拥有技能，进阶、分解、强化、升级

local DragonSkillOwnView = class("DragonSkillOwnView", PopupBaseView)
local DSAdvanceMgrIns = require("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedMgr").getInstance()
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')

local save_key = "DragonSkillOwnViewFilterNode_save_select"
local NUM_CELLS = 4
local FILTER_GROUP_NUM = 4
local CELL_WIDTH = 150
local CELL_HEIGHT = 185
local CELL_SELECT_HEIGHT = 200
function DragonSkillOwnView:ctor()
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 105, true)
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillOwnView.ccbi",0,nil,true,
    {"onClickBtnFaq","onSelectBtnClick",'onClickAllResolve','onConfirmBtnClick','onClickCloseFilter'
    ,'onAllEquipBtnClick','onAllOpBtnClick','onAllClassBtnClick','onAllStatusBtnClick','onClickAllLock'})
	self:initView()
end

function DragonSkillOwnView:initView()
    DSAdvanceMgrIns:getEvent('onResolveSkillBack'):add(self.onResolveBack,self)
    self.ui.m_filterNode:setVisible(false)
    self.ui.m_felterBgNode:setVisible(false)
    self.base_offset_y = 0
    self:initSearch()
    self:initStaticTxt()
    self:initFilterNodes()
    self:initTableView( )
    return true
end

function DragonSkillOwnView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_allEquipLabel, getLang('102145')},
        {self.ui.m_allOpLabel, getLang('102145')},
        {self.ui.m_allClassLabel, getLang('102145')},
        {self.ui.m_allStatusLabel, getLang('102145')},
        {self.ui.m_equipFilterLabel, getLang('111758')},
        {self.ui.m_opFilterLabel, getLang('52512320')},
        {self.ui.m_classFilterLabel, getLang('105411')},
        {self.ui.m_statusFilterLabel, getLang('110076')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
    local buttonTextArr = {
        {self.ui.m_confirmBtn, getLang('confirm')},
        {self.ui.m_btnAllResolve, getLang('9711882')},
        {self.ui.m_btnAllLock, getLang('52512331')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end

function DragonSkillOwnView:resetData()
    self.base_offset_y = 0
    self.m_curSelectInfo = nil
    self.m_selectIdx = nil
    self.m_hadInit = nil
    self:refreshTableView()
end

function DragonSkillOwnView:refreshData()
    self.m_allData = DragonSkillUtils.getAllOwnDragonSkill()
    self:refreshView()
end

function DragonSkillOwnView:refreshView(fromFilter)
    local oriDataNum = self.m_data and #self.m_data or 0
    --self.m_data = self:parseFilterData(self.m_allData)
    self:onSearch()
    local btnStr = self.m_allLocked and getLang('52512332') or getLang('52512331')
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAllLock, btnStr)
    if table.isNilOrEmpty(self.m_data) then
        self:resetData()
        return
    end
    table.sort(self.m_data, function(a, b)
        if a.isNew ~= b.isNew then
            return a.isNew
        elseif a.ownerId ~= b.ownerId then
            if a.ownerId == '' then
                return false
            elseif b.ownerId == '' then
                return true
            else
                return atoi(a.ownerId) < atoi(b.ownerId)
            end
        elseif a.quality ~= b.quality then
            return a.quality > b.quality
        elseif a.itemId ~= b.itemId then
            return atoi(a.itemId) > atoi(b.itemId)
        elseif a.strenLevel ~= b.strenLevel then
            return a.strenLevel > b.strenLevel
        elseif a.level ~= b.level then
            return a.level > b.level
        else
            return a.skillId < b.skillId
        end
    end)
    if fromFilter then
        self:resetData()
    elseif self.m_curSelectInfo then
        local info,luaIdx = table.find(self.m_data, function(cur)
            return cur.skillId == self.m_curSelectInfo.skillId
        end)
        if not table.isNilOrEmpty(info) then
            if math.ceil(oriDataNum / NUM_CELLS) ~= math.ceil(#self.m_data / NUM_CELLS) then
                self.m_cellHeightOffset = true
            end
            self:resetSelectCell( luaIdx-1 )
        else
            self:resetData()
        end
    elseif not self.m_curSelectInfo and oriDataNum == #self.m_data then
        self:refreshTableView()
    else
        self:resetData()
    end
end

function DragonSkillOwnView:initSearch()
    local FilterModelCtrl = Drequire("game.filter.OwnerFilter").FilterModelCtrl
    self.m_modelCtrl = FilterModelCtrl.new() 
    -- 设置龙筛选数据
    self:setFilterModel()
    --EquipmentGemController:setGemInlayNewViewFilterModel(self.m_modelCtrl)
    self.m_modelCtrl:setXmlMode("dragon_skill_select")
    self.m_modelCtrl:loadSelect(save_key)
    local FilterModel = Drequire("game.filter.OwnerFilter").FilterModel
   
    local node = Drequire("game.filter.OwnerFilterNode"):create()
    --self.m_selectNode = node
    self.ui.m_selectNode:addChild(node)
    self.ui.m_selectNode:setVisible(false)
    node:setOnClickConfirmCallback(function()
        self.ui.m_selectNode:setVisible(false)
        self:refreshView(true)
    end)
    node:setOnClickBgCallback(function()
        self:onClickBtnGemFilter()
    end)
    node:refreshNode(self.m_modelCtrl:getModels(), self.m_modelCtrl)
end

function DragonSkillOwnView:setFilterModel()
    local allDragons = DSAdvanceMgrIns:getAllDragonInfo()
    local dragonIds = {}
    local iconNode = {}
    -- 创建龙技能图标
    for k, v in ipairs4ScatteredT(allDragons) do
        table.insert(dragonIds, k)
        if k ~= '' then 
            local dragonData = allDragons[k]
            local icon_node = CCNode:create()
            local headPic = dragonData.head_icon .. '.png'
            local spritePic = CCLoadSprite:call("createSprite", headPic)
            if spritePic then
                spritePic:setScale(0.35)
                icon_node:addChild(spritePic)
            end
            DragonSkillUtils.setCircleColorBg(icon_node, atoi(dragonData.color), 45)
            table.insert(iconNode, icon_node)
        end
    end

    -- 空字符串代表未装备
    local icon_node = CCNode:create()
    local nameLab = cc.Label:create()
    nameLab:setAnchorPoint(cc.p(0.5, 0.5))
    nameLab:setSystemFontSize(20)
    nameLab:setColor( cc.c3b(255, 255, 255))
    nameLab:setString(getLang("52512324")) --未装备
    nameLab:setPositionX(10)
    icon_node:addChild(nameLab)
    table.insert(iconNode, icon_node)
    table.insert(dragonIds, '')
    -- self.m_dragonKeyTbl = {}
    -- for key, value in pairs(dragonIds) do
    --     self.m_dragonKeyTbl[value] = key
    -- end
   

    local data = {
        title = "111758",
        key = "ownerId",
        getValue = Filter_GetValueType.FromData,
        compare = Filter_ConditionType.Equal,
        value = dragonIds,
        iconNode = iconNode,
        hide = false,
        showAll = true,
        tag = 1
    }
    self.m_modelCtrl:addModelByData(data)


    -- 解锁 未解锁 筛选条件
    iconNode = {}
    local icon_node = CCNode:create()
    local nameLab = cc.Label:create()
    nameLab:setAnchorPoint(cc.p(0.5, 0.5))
    nameLab:setSystemFontSize(20)
    nameLab:setColor( cc.c3b(255, 255, 255))
    nameLab:setString(getLang("9711895")) --已锁定
    nameLab:setPositionX(10)
    icon_node:addChild(nameLab)
    table.insert(iconNode, icon_node)
    local icon_node = CCNode:create()
    local nameLab = cc.Label:create()
    nameLab:setAnchorPoint(cc.p(0.5, 0.5))
    nameLab:setSystemFontSize(20)
    nameLab:setColor( cc.c3b(255, 255, 255))
    nameLab:setString(getLang("9711894")) --未锁定
    nameLab:setPositionX(10)
    icon_node:addChild(nameLab)
    table.insert(iconNode, icon_node)
    local data = {
        title = "52792080",
        key = "isLock",
        getValue = Filter_GetValueType.FromData,
        compare = Filter_ConditionType.Equal,
        value = {"1","0"},
        iconNode = iconNode,
        hide = false,
        showAll = true,
        tag = 1
    }
    self.m_modelCtrl:addModelByData(data)

    
end

function DragonSkillOwnView:onSearch()
    if self.m_modelCtrl:isAll() then
        self.m_data = self.m_allData
    else
        self.m_data = self.m_modelCtrl:filter(self.m_allData)
    end

end
function DragonSkillOwnView:onClickBtnGemFilter()
    self.ui.m_selectNode:setVisible(not self.ui.m_selectNode:isVisible())
end

function DragonSkillOwnView:parseFilterData(allData)
    local data = {}
    local equipFilterData = self.m_filterDataTbl[1]
    local opFilterData = self.m_filterDataTbl[2]
    local classFilterData = self.m_filterDataTbl[3]
    local statusFilterData = self.m_filterDataTbl[4]
    self.m_allLocked = true
    for _,tmpData in ipairs(allData) do
        local advancedFilter = true
        if DSAdvanceMgrIns:checkIsAdvancedSkill(tmpData.itemId) then
            advancedFilter = statusFilterData[1]
        else 
            advancedFilter = statusFilterData[2]
        end
        if equipFilterData[self.m_dragonKeyTbl[tmpData.ownerId]] and opFilterData[tmpData.quality+1] 
        and classFilterData[tmpData.advancedLevel+1] and advancedFilter then
            table.insert(data, tmpData)
            if tmpData.isLock == 0 and self.m_allLocked then
                self.m_allLocked = false
            end
        end
    end
    return data
end

function DragonSkillOwnView:refreshTableView()
    local offset = self.m_tableView:getContentOffset()
    if self.m_waitInterface ~= nil then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
    self.m_tableView:reloadData()
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        offset.y = offset.y - self.base_offset_y
        self.m_tableView:setContentOffset(offset)
    end
end

function DragonSkillOwnView:onResolveBack(tbl)
    if table.isNilOrEmpty(tbl) then
        return
    end
    self:refreshData()
    local view = Drequire("game.NewDragon.DragonSkillOwn.DragonSkillResolveShow"):create(tbl)
    PopupViewController:addPopupView(view)
end

function DragonSkillOwnView:onCleanup()
    DSAdvanceMgrIns:getEvent('onResolveSkillBack'):remove(self.onResolveBack,self)
    DragonController:call("clearNewDragonSkillList")
end

function DragonSkillOwnView:onEnter()
    registerScriptObserver(self, self.refreshData, "dragonSkill_refresh_view")
    self.ui.m_titleTxt:setString(getLang('9711697'))
    UIComponent:call("showPopupView", 1)
    self:call("showCloseBtn", true)
    self:refreshData()
end

function DragonSkillOwnView:onExit()
    unregisterScriptObserver(self, "dragonSkill_refresh_view")
    self:call("showCloseBtn", false)
    self.m_modelCtrl:saveSelect(save_key)
end

function DragonSkillOwnView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52511233")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function DragonSkillOwnView:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_tableView.m_tableView:setBounceable(false)
    self.ui.m_listNode:addChild(self.m_tableView)
end

function DragonSkillOwnView:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    if luaIdx > #self.m_data then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.NewDragon.DragonSkillOwn.DragonSkillOwnCell"):create() 
    end
    local params = {
        parentIns = self,
        skillData = self.m_data[luaIdx],
        selectIdx = self.m_selectIdx,
        inSelectRow = self:checkInSelectRow(idx),
    } 
    cell:refreshCell(params, idx)
    return cell
end

function DragonSkillOwnView:numberOfCellsInTableView()
    return self.m_data and math.ceil(#self.m_data / NUM_CELLS) or 10
end

function DragonSkillOwnView:numberOfGridsInCell()
    return NUM_CELLS
end

function DragonSkillOwnView:gridSizeForTable(tab, idx)
    if self.m_selectIdx then
        local rowIdx = math.floor(self.m_selectIdx / NUM_CELLS)
        if rowIdx == idx then
            return CELL_WIDTH, CELL_HEIGHT + CELL_SELECT_HEIGHT
        end
    end
    return CELL_WIDTH, CELL_HEIGHT
end

function DragonSkillOwnView:resetSelectCell( idx )
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    self.base_offset_y = 0
    if not self.m_selectIdx then
        self.base_offset_y = CELL_SELECT_HEIGHT
    elseif self.m_cellHeightOffset then
        self.m_cellHeightOffset = false
        self.base_offset_y = -CELL_SELECT_HEIGHT
    end
    self.m_selectIdx = idx
    self.m_curSelectInfo = self.m_data[idx+1]
    self:refreshTableView()
end

function DragonSkillOwnView:checkInSelectRow( idx )
    if self.m_selectIdx and idx then
        local start_idx = math.floor(self.m_selectIdx / NUM_CELLS) * NUM_CELLS
        local end_idx = start_idx + NUM_CELLS - 1
        if idx >= start_idx and idx <= end_idx then
            return true
        end
    end
    return false
end

function DragonSkillOwnView:initFilterNodes()
    local allDragons = DSAdvanceMgrIns:getAllDragonInfo()
    local dragonIds = {}
    for k, v in ipairs4ScatteredT(allDragons) do
        table.insert(dragonIds, k)
    end
    -- 空字符串代表未装备
    table.insert(dragonIds, '')
    self.m_dragonKeyTbl = {}
    for key, value in pairs(dragonIds) do
        self.m_dragonKeyTbl[value] = key
    end
    local decsTbl = {
        -- dragons
        dragonIds,
        --quality
        {getLang('41576295'),getLang('41576294'),getLang('41576293'),
            getLang('41576292'),getLang('41576291'),getLang('103072'),},
        --advanced
        {
            getLang('52512321'),getLang('52512322'),
            CCCommonUtilsForLua:isFunOpenByKey("show_filter_advance_level_2") and getLang('52512662') or nil,
            getLang("52512876")
   
        },
        --status
        {getLang('52512327'),getLang('52512328')}
    }
    local nodeBaseTbl = {
        self.ui.m_equipBaseNode,self.ui.m_opBaseNode,self.ui.m_classBaseNode,self.ui.m_statusBaseNode,
    }
    local selectAllNodeTbl = {
        self.ui.m_equipAllNode,self.ui.m_opAllNode,self.ui.m_classAllNode,self.ui.m_statusAllNode,
    }
    self.m_filterNodeTbl = {}
    self.m_filterDataTbl = {}
    for i = 1,FILTER_GROUP_NUM do
        local filterTbl = decsTbl[i]
        local tmpFilterNodes = {}
        local tmpFilterData = {}
        for idx,selectDecs in ipairs(filterTbl) do
            local callback = function(group_idx,idx,status)
                self:onSelected(group_idx,idx,status)
            end
            local initSelected = true
            local params = {
                group_idx = i,
                idx = idx,
                selectDecs = selectDecs,
                onSelected = callback,
                status = initSelected,
            }
            local tmpNode = Drequire('utils.commonFilterNode'):create(params)
            if i == 1 then
                tmpNode.ui.m_descLabel:setVisible(selectDecs == '')
                if selectDecs ~= '' then
                    local dragonData = allDragons[selectDecs]
                    local headPic = dragonData.head_icon .. '.png'
                    local spritePic = CCLoadSprite:call("createSprite", headPic)
                    if spritePic then
                        spritePic:setScale(0.35)
                        tmpNode.ui.m_picNode:addChild(spritePic)
                        DragonSkillUtils.setCircleColorBg(tmpNode.ui.m_picNode, atoi(dragonData.color), 45)
                    end
                else
                    tmpNode.ui.m_descLabel:setString(getLang('52512324'))
                end
            end
            tmpNode:setPositionY(-idx*50)
            nodeBaseTbl[i]:addChild(tmpNode)
            table.insert(tmpFilterNodes, tmpNode)
            table.insert(tmpFilterData, initSelected)
        end
        selectAllNodeTbl[i]:setPositionY(-(#tmpFilterNodes+1.5)*50)
        self.m_filterNodeTbl[i] = tmpFilterNodes
        self.m_filterDataTbl[i] = tmpFilterData
    end
    self.m_selectAllSprTbl = {
        self.ui.m_allEquipSpr,self.ui.m_allOpSpr,self.ui.m_allClassSpr,self.ui.m_allStatusSpr,
    }
end

function DragonSkillOwnView:onSelected(group_idx, idx, status)
    local filterData = self.m_tmpFilterDataTbl[group_idx]
    if not table.isNilOrEmpty(filterData) then
        filterData[idx] = status
        local info = table.find(filterData, function(cur)
            return not cur
        end)
        self.m_selectAllSprTbl[group_idx]:setVisible(info==nil)
    end
end

function DragonSkillOwnView:onSelectBtnClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    -- -- 打开过滤器存一份临时数据，点击确认时再复制给正式数据
    -- self.m_tmpFilterDataTbl = clone(self.m_filterDataTbl)
    -- self.m_showFilter = not self.m_showFilter
    -- for group_idx=1,FILTER_GROUP_NUM do
    --     local filterNodes = self.m_filterNodeTbl[group_idx]
    --     local filterData = self.m_tmpFilterDataTbl[group_idx]
    --     for idx = 1, #filterData do
    --         filterNodes[idx]:setSelectStatus(filterData[idx])
    --     end
    --     local info = table.find(filterData, function(cur)
    --         return not cur
    --     end)
    --     self.m_selectAllSprTbl[group_idx]:setVisible(info==nil)
    -- end
    -- self.ui.m_filterNode:setVisible(self.m_showFilter)
    -- self.ui.m_felterBgNode:setVisible(self.m_showFilter)
    self.ui.m_selectNode:setVisible(not self.ui.m_selectNode:isVisible())
end

function DragonSkillOwnView:onClickAllResolve(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    if table.isNilOrEmpty(self.m_data) then
        return
    end

    local view = Drequire("game.NewDragon.DragonSkillOwn.DragonSkillResolveAllView"):create(self.m_data)
    PopupViewController:addPopupView(view)
end

function DragonSkillOwnView:onConfirmBtnClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self.m_showFilter = false
    self.ui.m_filterNode:setVisible(false)
    self.ui.m_felterBgNode:setVisible(false)
    self.m_filterDataTbl = clone(self.m_tmpFilterDataTbl)
    self:refreshView(true)
end

function DragonSkillOwnView:onClickCloseFilter(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self.m_showFilter = false
    self.ui.m_filterNode:setVisible(false)
    self.ui.m_felterBgNode:setVisible(false)
end

function DragonSkillOwnView:onAllEquipBtnClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self:resetAllSelectData(1)
end

function DragonSkillOwnView:onAllOpBtnClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self:resetAllSelectData(2)
end

function DragonSkillOwnView:onAllClassBtnClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self:resetAllSelectData(3)
end

function DragonSkillOwnView:onAllStatusBtnClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self:resetAllSelectData(4)
end

function DragonSkillOwnView:resetAllSelectData(group_idx)
    local filterData = self.m_tmpFilterDataTbl[group_idx]
    local info = table.find(filterData, function(cur)
        return not cur
    end)
    --若查到未选的子项，则当前是未选全部的状态。
    local status = info ~= nil
    local filterNodes = self.m_filterNodeTbl[group_idx]
    for idx = 1, #filterData do
        filterData[idx] = status
        filterNodes[idx]:setSelectStatus(status)
    end
    self.m_selectAllSprTbl[group_idx]:setVisible(status)
end

function DragonSkillOwnView:onClickAllLock(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local skillIdTbl = {}
    local lock = self.m_allLocked and 1 or 0 --0:加锁；1:解锁
    for _,v in ipairs(self.m_data) do
        if self.m_allLocked and v.belongId == "all" then
            table.insert(skillIdTbl, v.skillId)
        elseif not self.m_allLocked and v.isLock == 0 then
            table.insert(skillIdTbl, v.skillId)
        end
    end
    if not table.isNilOrEmpty(skillIdTbl) then
        if self.m_waitInterface == nil then
            self.m_waitInterface = GameController:call("showWaitInterface1",self.ui.m_btnAllLock, 64, 0)
        end
        local cmd = NewDragonSkillLockCmd.create(lock, skillIdTbl)
        cmd:send()
    end
end

return DragonSkillOwnView
