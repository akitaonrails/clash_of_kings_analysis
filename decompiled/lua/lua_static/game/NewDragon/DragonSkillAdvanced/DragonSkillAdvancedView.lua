-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能进阶列表-进阶
-- 只展示可进阶龙技能
local DragonSkillAdvancedView = class("DragonSkillAdvancedView", PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
local FILTER_GROUP_NUM = 3
function DragonSkillAdvancedView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillAdvancedView.ccbi",0,nil,true,
    {"onClickBtnFaq",'onConfirmBtnClick','onAllLevelBtnClick','onAllOpBtnClick',
    'onAllClassBtnClick','onAllStatusBtnClick','onSelectBtnClick'})
	self:initView()
end
function DragonSkillAdvancedView:initView()
    self.ui.m_filterNode:setVisible(false)
    self.m_tableView = Utils.createMultiColTableView({parent = self.ui.m_infoList, owner = self})
    self.m_ownSkillItemData,self.m_ownSkillData = self:getMgrIns():getAllObtainXmlId()
    self:initFilterNodes()
    self:initStaticTxt()
    self:refreshView()
end

function DragonSkillAdvancedView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_allOpLabel, getLang('102145')},
        {self.ui.m_allClassLabel, getLang('102145')},
        {self.ui.m_allStatusLabel, getLang('102145')},
        {self.ui.m_opFilterLabel, getLang('221054')},
        {self.ui.m_classFilterLabel, getLang('105411')},
        {self.ui.m_statusFilterLabel, getLang('110076')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
    local buttonTextArr = {
        {self.ui.m_confirmBtn, getLang('confirm')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end

function DragonSkillAdvancedView:initFilterNodes()
    local decsTbl = {
        --种类
        {getLang('128000'),getLang('128001'),getLang('128002')},
        --状态
        {getLang('9711893'),getLang('9711892')},
        --可操作
        {getLang('133087'),getLang('133088')},
    }
    local nodeBaseTbl = {
        self.ui.m_classBaseNode,self.ui.m_statusBaseNode,self.ui.m_opBaseNode
    }
    local selectAllNodeTbl = {
        self.ui.m_classAllNode,self.ui.m_statusAllNode,self.ui.m_opAllNode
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
        self.ui.m_allClassSpr,self.ui.m_allStatusSpr,self.ui.m_allOpSpr
    }
end

function DragonSkillAdvancedView:onSelected(group_idx, idx, status)
    local filterData = self.m_tmpFilterDataTbl[group_idx]
    if not table.isNilOrEmpty(filterData) then
        filterData[idx] = status
        local info = table.find(filterData, function(cur)
            return not cur
        end)
        self.m_selectAllSprTbl[group_idx]:setVisible(info==nil)
    end
end

function DragonSkillAdvancedView:refreshView(fromFilter)
    local allData = self:getMgrIns():getLocalXmlData()
    local data = self:parseFilterData(allData)
    table.sort(data, function(a, b)
        if a.canAdvanced ~= b.canAdvanced then
            return a.canAdvanced
        elseif a.advanced_level ~= b.advanced_level then
            return a.advanced_level > b.advanced_level
        else
            return a.id > b.id
        end
    end)
    self.m_data = data
    if fromFilter then
        self.m_tableView:reloadData()
    else
        self:refreshTableView()
    end
end

function DragonSkillAdvancedView:parseFilterData(allData)
    local data = {}
    local ownSkillItemData = self.m_ownSkillItemData
    local classFilterData = self.m_filterDataTbl[1]
    local statusFilterData = self.m_filterDataTbl[2]
    local opFilterData = self.m_filterDataTbl[3]
    for _,tmpData in ipairs(allData) do
        local dragonSkills = self:getMgrIns().getObtainDragonSkillsWithItemId(tmpData.id, self.m_ownSkillData)
        local hadEquip = false
        if not table.isNilOrEmpty(dragonSkills) then
            for _,ownSkill in ipairs(dragonSkills) do
                if not string.isNilOrEmpty(tmpData.ownerId) then
                    hadEquip = true
                end
            end
        end
        --临时处理：默认为战斗
        local subtype = tmpData.subtype and atoi(tmpData.subtype) or 1
        local equipFilter = true
        if hadEquip then
            equipFilter = statusFilterData[1] 
        else 
            equipFilter = statusFilterData[2]
        end
        local advancedFilter = true
        local canAdvanced, baseSkillId = self:getMgrIns():checkCanAdvancedWithTargetItemId(tmpData.id, self.m_ownSkillData)
        tmpData.canAdvanced = canAdvanced
        if canAdvanced then
            advancedFilter = opFilterData[1] 
            tmpData.baseSkillId = baseSkillId
        else 
            advancedFilter = opFilterData[2]
            tmpData.baseSkillId = nil
        end
        if classFilterData[subtype] and equipFilter and advancedFilter then
            tmpData.is_obtain = ownSkillItemData[tmpData.id] or 0
            table.insert(data, tmpData)
        end
    end
    return data
end

function DragonSkillAdvancedView:refreshTableView()
    local offset = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.m_tableView:setContentOffset(offset)
    end
end

function DragonSkillAdvancedView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedMgr").getInstance()
    end
    return self.m_mgrIns
end

function DragonSkillAdvancedView:onCleanup()
end

function DragonSkillAdvancedView:onEnter()
    registerScriptObserver(self, self.refreshView, "dragonSkill_refresh_view")
    self.ui.m_titleTxt:setString(getLang('190010'))
    UIComponent:call("showPopupView", 1)
    self:call("showCloseBtn", true)
end

function DragonSkillAdvancedView:onExit()
    unregisterScriptObserver(self, "dragonSkill_refresh_view")
    self:call("showCloseBtn", false)
end

function DragonSkillAdvancedView:gridAtIndex(tab, idx)
    if idx >= #self.m_data then
		return nil
	end
    local dataIdx = idx+1
    local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedCell"):create() 
	end
	cell:refreshCell(self.m_data[dataIdx], idx);
	return cell
end

function DragonSkillAdvancedView:numberOfCellsInTableView(tab)
    return math.ceil(#self.m_data / 3)
end

function DragonSkillAdvancedView:numberOfGridsInCell(tab)
    return 3
end

function DragonSkillAdvancedView:gridSizeForTable(tab, idx)
    return 200, 220
end

function DragonSkillAdvancedView:onConfirmBtnClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self.m_showFilter = false
    self.ui.m_filterNode:setVisible(false)
    self.m_filterDataTbl = clone(self.m_tmpFilterDataTbl)
    self:refreshView(true)
end

function DragonSkillAdvancedView:onAllClassBtnClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self:resetAllSelectData(1)
end

function DragonSkillAdvancedView:onAllStatusBtnClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self:resetAllSelectData(2)
end

function DragonSkillAdvancedView:onAllOpBtnClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self:resetAllSelectData(3)
end

function DragonSkillAdvancedView:resetAllSelectData(group_idx)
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

function DragonSkillAdvancedView:onSelectBtnClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    -- 打开过滤器存一份临时数据，点击确认时再复制给正式数据
    self.m_tmpFilterDataTbl = clone(self.m_filterDataTbl)
    self.m_showFilter = not self.m_showFilter
    for group_idx=1,FILTER_GROUP_NUM do
        local filterNodes = self.m_filterNodeTbl[group_idx]
        local filterData = self.m_tmpFilterDataTbl[group_idx]
        for idx = 1, #filterData do
            filterNodes[idx]:setSelectStatus(filterData[idx])
        end
        local info = table.find(filterData, function(cur)
            return not cur
        end)
        self.m_selectAllSprTbl[group_idx]:setVisible(info==nil)
    end
    self.ui.m_filterNode:setVisible(self.m_showFilter)
end

return DragonSkillAdvancedView
