-- @Author: yanwei
-- @Date: 2022-02-25 17:25:42
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-25 17:25:42
-- 圣物供奉界面
local RelicUseView = class('RelicUseView', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')
local RelicBase = Drequire('game.NightCity.relic.RelicBase')
local RelicUseCell = class('RelicUseCell', CCTableViewCell)
local RelicUseItem = class('RelicUseItem', cc.Node)

function RelicUseView:create(conSize)
    local view = RelicUseView.new()
    CCBLoadFile('RelicUseView', view, conSize)
    view:initView()
    return view
end

function RelicUseView:initView()
    -- body
    registerNodeEventHandler(self)
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		local cSize = self.m_bgColor:getContentSize()
		self.m_bgColor:setContentSize(cc.size(cSize.width, cSize.height+Cocos_iPhoneXBottomSpace))
	end
    self.control = RelicController:getInstance()
    self.relicModel = self.control:getRelicModel()
    self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self})
end

function RelicUseView:updateView()
    -- body
    self.m_dataList = self.relicModel:getRelicBuildingList()
    Utils.reloadData(self.m_tableView)
end

function RelicUseView:cellSizeForTable(tab, idx)
    -- body
    return 640, 332
end

function RelicUseView:tableCellAtIndex(tab, idx)
    if idx+1 > #self.m_dataList then
        return nil
    end
    local cell = tab:dequeueCell()
    if not cell then
        cell = RelicUseCell:create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)

    return cell
end

function RelicUseView:numberOfCellsInTableView(tab)
    return #self.m_dataList
end

function RelicUseView:onUnlockSlotPos()
    -- 解锁
    self:updateView()
end

function RelicUseView:onConsecrate(tbl)
    -- 替换
    self:updateView()
    local buildingId = tbl.buildingId
    local relicId = tbl.relicId
    local index = -1 -- item下标
    local tabIdx = -1 --cell下标
    for i,v in ipairs(self.m_dataList) do
        if v.buildingId == buildingId then
            tabIdx = i-1
            local levels = v.levels
            for j,info in ipairs(levels) do
                if info.relicId == relicId then
                    index = j
                    break
                end
            end
            break
        end
    end
    local cell = self.m_tableView:cellAtIndex(tabIdx)
    if cell then
        cell:showMoveAction(index)
    end
end

function RelicUseView:onUnConsecrate()
    -- 卸下
    self:updateView()
end

function RelicUseView:onEnter()
    -- body
    gNotifierCenter:listen(Events.RelicOnUnlockSlotPos, self.onUnlockSlotPos, self)
    gNotifierCenter:listen(Events.RelicOnConsecrate, self.onConsecrate, self)
    gNotifierCenter:listen(Events.RelicOnUnconsecrate, self.onUnConsecrate, self)
end

function RelicUseView:onExit()
    -- body
    gNotifierCenter:ignoreScope(self)
end

------------RelicUseCell-------------
function RelicUseCell:create()
    local view = RelicUseCell.new()
    CCBLoadFile('RelicUseCell', view)
    view:initView()
    return view
end

function RelicUseCell:initView()
    self.m_items = {}
    for i = 1, 6 do
        local item = RelicUseItem:create()
        self['m_nodeItem'..i]:addChild(item)
        table.insert(self.m_items, item)
    end
    self.m_btnDetail:setSwallowsTouches(false)
    CCCommonUtilsForLua:setButtonTitle(self.m_btnDetail, getLang('4502019'))
end

function RelicUseCell:refreshCell(info, idx)
    -- items
    self.m_info = info
    local levels = info.levels
    for i = 1, 6 do
        local item = self.m_items[i]
        local data = levels[i]
        item:setVisible(not not data)
        if data then
            item:refreshItem(data, i, info)
        end
    end
    -- building
    local buildingCfg = info.buildingCfg
    local buildingObj = info.buildingObj
    local unlocks = tonumber(buildingObj.unlocks or 0)
    local maxNum = tonumber(buildingCfg.maxNum)
    self.m_nodeDesc:setVisible(unlocks<maxNum)
    if unlocks<maxNum then
        self.m_lblDesc:setString(levels[unlocks+1].task.dialog)
    end
    RelicBase:setBuilding(self.m_sprBuild, buildingCfg.icon or '')

    self.m_lblTitle:setString(getLang(buildingCfg.name))
end

function RelicUseCell:onClickDetail()
    -- 属性详情
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire('game.NightCity.relic.view.RelicUseDetailView'):create(self.m_info)
    PopupViewController:addPopupView(view)
end

function RelicUseCell:showMoveAction(itemIdx)
    -- 飞的动画
    local nodeItem = self['m_nodeItem'..itemIdx]
    if not nodeItem then
        return
    end
    local startPos = nodeItem:getParent():convertToWorldSpace(cc.p(nodeItem:getPosition()))
    startPos = self.m_nodeEffect:convertToNodeSpace(startPos)
    local endPos = self.m_btnDetail:getParent():convertToWorldSpace(cc.p(self.m_btnDetail:getPosition()))
    endPos = self.m_nodeEffect:convertToNodeSpace(endPos)
    RelicBase:playMoveAction({parent = self.m_nodeEffect, startPos = startPos, endPos = endPos})
end


-----------RelicUseItem---------
function RelicUseItem:create()
    local view = RelicUseItem.new()
    CCBLoadFile('RelicUseItem', view)
    view:initView()
    return view
end

function RelicUseItem:initView()
    -- body
    self.control = RelicController:getInstance()
    self.relicModel = self.control:getRelicModel()
    self.configModel = self.control:getConfigModel()
    self.m_k9 = self.configModel:getDataConfigByKey('k9')
    self.m_btn:setSwallowsTouches(false)
end

function RelicUseItem:refreshItem(info, idx, bInfo)
    -- body
    self.m_info = info
    self.m_idx = idx
    self.m_state = 0 --0未解锁 1已解锁未安装 2已安装
    self.m_bInfo = bInfo
    local unlock = info.unlock
    if unlock then
        self.m_state = 1
    end
    local relicId = info.relicId
    if not string.isNilOrEmpty(relicId) then
        self.m_state = 2
        local relicObj = self.relicModel:getRelicById(relicId)
        RelicBase:setRelicUI({
            color = self.m_sprColor,
            icon = self.m_sprIcon,
            star = {node=self.m_nodeStar}
        }, relicObj)
    end
    self.m_nodeLock:setVisible(self.m_state == 0)
    self.m_nodeAdd:setVisible(self.m_state == 1)
    self.m_nodeObj:setVisible(self.m_state == 2)
    self.m_redPoint:setVisible(info.redPoint)
end

function RelicUseItem:onClickBtn()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 更换/解锁
    if self.m_state == 0 then
        -- 解锁
        local unlockNum = #self.m_bInfo.relics
        local costCount = self.m_k9
        costCount = tonumber(costCount)
        --52376406=未达成解锁条件！\n需要花费{0}金币解锁槽位。\n你确认解锁吗？
        local dialog = Drequire('game.NightCity.relic.common.RelicDialog'):create({content = getLang("52376406", CC_CMDITOA(costCount))})
        dialog:setButtonState({{callback = function ()
            local cmdManager = self.control:getCmdManager()
            cmdManager:reqUnlockSlotPos(self.m_bInfo.buildingId)
        end},{}})
        PopupViewController:addPopupView(dialog)
    elseif self.m_state == 1 then
        -- 安装
        local view = Drequire('game.NightCity.relic.view.RelicUseChange'):create(self.m_bInfo, self.m_idx)
        PopupViewController:addPopupView(view)
    else
        -- 替换
        local view = Drequire('game.NightCity.relic.view.RelicDetailView'):create(self.m_info.relicId)
        PopupViewController:addPopupView(view)
        view:updateBottom({state = 'change', callback1 = function ()
            -- 替换
            view = Drequire('game.NightCity.relic.view.RelicUseChange'):create(self.m_bInfo, self.m_idx)
            PopupViewController:addPopupView(view)
        end, callback2 = function()
            -- 卸下
            -- 52376519=卸下
            -- 52376520=卸下后相关属性不再生效！\n确认要卸下？
            local dialog = Drequire('game.NightCity.relic.common.RelicDialog'):create({title = getLang('52376519'), content = getLang("52376520")})
            dialog:setButtonState({{callback = function ()
                local cmdManager = self.control:getCmdManager()
                cmdManager:reqUnconsecrate(self.m_info.relicId)
            end}})
            PopupViewController:addPopupView(dialog)
        end})
    end
end

return RelicUseView