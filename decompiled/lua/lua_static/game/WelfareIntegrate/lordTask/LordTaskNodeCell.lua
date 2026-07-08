-- @Author: yanwei
-- @Date: 2022-06-16 15:29:59
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-06-16 15:29:59
-- 领主任务cell
local LordTaskNodeCell = class('LordTaskNodeCell', CCTableViewCell)
local Utils = Drequire('game.formationTrain.utils.Utils')

function LordTaskNodeCell:create()
    local cell = LordTaskNodeCell.new()
    CCBLoadFile('LordTaskNodeCell', cell)
    cell:initView()
    return cell
end

function LordTaskNodeCell:initView()
    self.control = LordTaskController:getInstance()
    self.m_listData = {}
    self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self, direction = cc.SCROLLVIEW_DIRECTION_HORIZONTAL})
end

function LordTaskNodeCell:refreshCell(info, idx)
    -- body
    self.m_taskObj = info
    self.m_idx = idx
    local baseConfig = info.baseConfig
    local tpe = baseConfig.type -- 1主 2支 
    local img_type = 'lordTask_type_'..tpe..'.png'
    self.m_sprType:setSpriteFrame(CCLoadSprite:loadResource(img_type))
    self.m_lblName:setString(getLang(baseConfig.name))
    local des = {}
    local show_num = baseConfig.show_num
    if show_num == '1' then
        des = {'(', info.process, '/', baseConfig.task_num, ')'}
    end
    table.insert(des, getLang(baseConfig.des))
    self.m_lblDesc:setString(table.concat(des, ''))
    local icon = baseConfig.icon
    local iconpara = baseConfig.iconpara
    if iconpara == '1' then
        -- 建筑
        local resType = GlobalData:call("shared"):getProperty("contryResType")
        icon = icon..'_'..resType
    end
    icon = icon..'.png'
    self.m_sprIcon:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
    local size = self.m_sprIcon:getContentSize()
    local scale = 100/size.width
    scale = math.min(scale, 1)
    self.m_sprIcon:setScale(scale)
    self.m_rewardId = baseConfig.rewardid
    XEvtTimer:getRewardById(self.m_rewardId, function (rwdData, rewardId)
        -- body
        self:dealReward(rwdData, rewardId)
    end)
    --btn
    local state = info.state
    self.m_btnGo:setVisible(state == '0')
    self.m_btnGet:setVisible(state == '1')
    local btnDialog = getLang('106228')--106228=前往
    if state == '1' then
        btnDialog = getLang('140234')--140234=领取
    end
    self.m_btnLabel:setString(btnDialog)
end

function LordTaskNodeCell:dealReward(rwdData, rewardId)
    -- body
    if not rwdData then
        return
    end
    if rewardId ~= self.m_rewardId then
        return
    end
    self.m_listData = {}
    for i,v in ipairs(rwdData) do
        table.insert(self.m_listData, v)
    end
    self.m_tableView:reloadData()
end

function LordTaskNodeCell:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
    end
    cell:refreshCell(self.m_listData[idx+1], idx)
    return cell
end

function LordTaskNodeCell:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function LordTaskNodeCell:cellSizeForTable(tab, idx)
    return 90, 90
end

function LordTaskNodeCell:onClickGet()
    -- 领取
    self.control:reqRewardTask(self.m_taskObj.taskId)
end

function LordTaskNodeCell:onClickGo()
    -- 前往
    self.control:jumpTask(self.m_taskObj.taskId)
end

return LordTaskNodeCell