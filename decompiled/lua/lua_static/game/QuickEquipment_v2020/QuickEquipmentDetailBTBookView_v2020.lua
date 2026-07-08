--[[
    QuickEquipmentDetailBTBookView_v2020
    一键切换 - 阵法
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")
local BattleBookCtl = require("game.BattleBook.BattleBookCtl").getInstance()
local BattleBookConst = require("game.BattleBook.BattleBookConst")

local QuickEquipmentDetailBTBookView_v2020 = class("QuickEquipmentDetailBTBookView_v2020", cc.Layer)

function QuickEquipmentDetailBTBookView_v2020:create(params)
    local view = QuickEquipmentDetailBTBookView_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailBTBookView_v2020_ui"):create(view, 0, params.viewSize)
    if view:initView(params) then
        return view
    end
end

function QuickEquipmentDetailBTBookView_v2020:initView(params)

    QuickEquipmentController_v2020.getInstance().firstPrompt = false 
    self.saveBtn = params.saveBtn

    self.config = BattleBookCtl:getConfig()

    self:setPositionY(params.viewSize.height)

    self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function (table, idx) return self:tableCellSizeForIndex(table, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function (table, idx) return self:tableCellAtIndex(table, idx)      end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function (table)      return self:numberOfCellsInTableView(table)   end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:setBounceable(false)

    return true
end

function QuickEquipmentDetailBTBookView_v2020:refreshView()
    self.selfTacticsUid = self.tacticsUid
    self:updataData()
    self.m_tableView:reloadData()
end


function QuickEquipmentDetailBTBookView_v2020:getAttrData(bookInfo)
	local BattleBookConst = require("game.BattleBook.BattleBookConst")
	local effectIndex = bookInfo and bookInfo.effectIndex or "6"
	local data = {}
	local advanceEffect = {}
	local attData = {}
    
	local maxGeneration = self.config:getMaxGeneration()
	for generation = 1, maxGeneration do
		local baseConfigs = self.config:getBaseConfigsByArmy(generation,bookInfo.armyType)
		for i,v in ipairs(baseConfigs) do
			local level = bookInfo and bookInfo.levels[tonumber(v.index)] or 0
			local upConfig = self.config:getUpConfigByLv(v.id,level) 
			if v.skillType == BattleBookConst.SKILLTYPE.BASE then
				local effectDesc = self.config:getEffectConfig(upConfig)
				effectDesc.type = BattleBookConst.ATTRCELL.BOOK
				if  not attData[effectDesc.dialogId] then
					attData[effectDesc.dialogId] = effectDesc
				else
					local cellData = attData[effectDesc.dialogId]
					cellData.valueCfgNum = cellData.valueCfgNum + effectDesc.valueCfgNum
					cellData.value = DataController.LuaEffectController:getEffectFormatStr(cellData.effect,cellData.valueCfgNum)
				end
			else
				if effectIndex == v.index then -- 已激活
					local wearType = self.marchDict and  BattleBookConst.WEARTYPE.ZHENFA or BattleBookConst.WEARTYPE.HERO 
					local effectDesc = self.config:getEffectConfig(upConfig,wearType)
					effectDesc.type = BattleBookConst.ATTRCELL.BOOK
					advanceEffect = effectDesc
				end
			end
		end
	end
	
	for key, v in pairs(attData) do
		table.insert(data,v)
	end
	table.insert(data,advanceEffect)

    return  data
end

function QuickEquipmentDetailBTBookView_v2020:getOriginData()
    if not self.m_originData then
        self.m_originData = {}
        self.m_nameIndexData = {}
        local globalIdx = 1
        for index, pageData in ipairs(self.m_allPages) do
            local bookInfo = BattleBookCtl:getBookInfoByUuid( pageData )
            if bookInfo then
                table.insert(self.m_originData, {
                    type = 0,
                    index = index,
                    name =  bookInfo.bookName,
                    globalIdx = globalIdx,
                    parentIdx = nil,
                    isOpen = false,
                    tableView = self.m_tableView,
                    select =  state == "1",
                    bookInfo = bookInfo
                })
                table.insert(self.m_nameIndexData, globalIdx)

                local parentIdx = globalIdx
                globalIdx = globalIdx + 1
                local totalDatas = self:getAttrData(bookInfo)
                for subIndex, effect in ipairs(totalDatas) do
                    if effect then
                        table.insert(self.m_originData, {type = 1, effect = effect, globalIdx = globalIdx, parentIdx = parentIdx, subIndex = subIndex, tableView = self.m_tableView})
                        globalIdx = globalIdx + 1
                    end
                end
             end
        end
    end
end

function QuickEquipmentDetailBTBookView_v2020:updataData()
    -- 重置数据
    self.m_data = {}
    for index, value in ipairs(self.m_originData) do
        local noParent = value.parentIdx == nil
        if noParent or self.m_originData[value.parentIdx].isOpen then
            table.insert(self.m_data, value)
        elseif not noParent then
            -- 有父节点并且父节点关闭，则子节点关闭（前序遍历，父节点一定在子节点前面，无需考虑self.m_originData中父子元素的前后顺序问题）
            value.isOpen = false
        end
    end
end

function QuickEquipmentDetailBTBookView_v2020:checkChanged()
    if self.selfTacticsUid == self.tacticsUid then
        return false
    end
    return true
end

function QuickEquipmentDetailBTBookView_v2020:showHideIndex(globalIdx)
    self.m_originData[globalIdx].isOpen = not self.m_originData[globalIdx].isOpen
    self:updataData()
    local oldOffset = self.m_tableView:getContentOffset()
    local oldContent = self.m_tableView:getContentSize()
    self.m_tableView:reloadData()
    local newContent = self.m_tableView:getContentSize()
    local newOffset = cc.p(oldOffset.x, oldOffset.y - (newContent.height - oldContent.height))
    self.m_tableView:setContentOffset(newOffset)
end

function QuickEquipmentDetailBTBookView_v2020:onUpdateGuard(selectFormation)
    if selectFormation.select then
        self.selfTacticsUid = selectFormation.index
    else
        self.selfTacticsUid = 0
    end
    
    self.saveBtn:setEnabled(self:checkChanged())
end

function QuickEquipmentDetailBTBookView_v2020:reset()
    self:refreshView()
    if self:checkChanged() then
        self.saveBtn:setEnabled(true)
    end
end

function QuickEquipmentDetailBTBookView_v2020:saveData()
    if self:checkChanged() then

        local tacticsUid = self.m_allPages[self.selfTacticsUid] or ""
        QuickEquipmentController_v2020.getInstance():saveTacticsData(tacticsUid)
        self.saveBtn:setEnabled(false)
    end
end

function QuickEquipmentDetailBTBookView_v2020:onShow()
   
    self.m_allPages = BattleBookCtl:getCreateBookUuid()
    
    self.tacticsUid = QuickEquipmentController_v2020.getInstance():getSettingTacticsUid()
    self.m_originData = nil
    self:getOriginData()
    self:refreshView()
    self.saveBtn:setEnabled(false)
end

function QuickEquipmentDetailBTBookView_v2020:onEnter()
    registerScriptObserver(self, self.refreshView, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentDetailBTBookView_v2020:onExit()
    unregisterScriptObserver(self, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentDetailBTBookView_v2020:tableCellSizeForIndex(table, idx)
    if idx >= #self.m_data then
        return 0, 0
    end

    local cellData = self.m_data[idx+1]
    if not cellData then
        return 0, 0
    end

    -- 阵法名
    if cellData.type == 0 then
        return 640, 75
    end

    -- 阵法属性
    if cellData.type == 1 then
        return 640, 50
    end

    return 640, 75
end

function QuickEquipmentDetailBTBookView_v2020:tableCellAtIndex(table, idx)
    if idx >= #self.m_data then
        return nil
    end

    local cell = table:dequeueCell()
    local info = self.m_data[idx+1]
    if idx < #self.m_data then
        if cell then
            cell:setData(info)
        else
            cell = Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailBTBookCell_v2020"):create(info, self)
        end
    end
    return cell
end

function QuickEquipmentDetailBTBookView_v2020:numberOfCellsInTableView(table)
    return #self.m_data
end


return QuickEquipmentDetailBTBookView_v2020