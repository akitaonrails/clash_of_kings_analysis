-- @Author: yanwei
-- @Date: 2022-07-21 18:06:49
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-21 18:06:49
-- 新手boss 阶段3
local TutorialBossStage3 = class('TutorialBossStage3', cc.Node)
local TutorialBossResourceCell = class('TutorialBossResourceCell', cc.TableViewCell)
local Utils = Drequire('game.formationTrain.utils.Utils')

function TutorialBossStage3:create(conSize, control)
    local node = TutorialBossStage3.new()
    CCBLoadFile('TutorialBossStage3', node, conSize)
    if node:initView(control) then
        return node
    end
end

function TutorialBossStage3:initView(control)
    registerNodeEventHandler(self)
    self.control = control or TutorialBossController:getInstance()
    self.bossModel = self.control:getBossModel()

    self.m_dataList = {}
    self.m_rewardList = {}
    self.m_tableViewRwd = Utils.createTableView({owner=self,parent=self.m_nodeResource, direction=cc.SCROLLVIEW_DIRECTION_HORIZONTAL})
    self.m_tableView = Utils.createTableView({owner=self,parent=self.m_nodeList})

    self.m_lbState:setString(getLang('52567019'))
    self.m_lblDesc:setString(getLang('52567020'))
    self.m_lblResource:setString(getLang('52567021'))
    self.m_lblTitle:setString(getLang('52567022'))
    self.m_lb3:setString(getLang('52567025'))
    return true
end

function TutorialBossStage3:refreshView()
    --奖励
    self.m_rewardId = self.control:getDataConfig('tutorial_world_boss3', 'k1')
    XEvtTimer:getRewardById(self.m_rewardId, function (rwdData, rewardId)
        -- body
        self:dealReward(rwdData, rewardId)
    end)
    -- resourceList
    self.m_dataList = self.bossModel:getResourceList()
    Utils.reloadData(self.m_tableView)
end

function TutorialBossStage3:dealReward(rwdData, rewardId)
    -- body
    if not rwdData then
        return
    end
    if rewardId ~= self.m_rewardId then
        return
    end
    self.m_rewardList = {}
    for i,v in ipairs(rwdData) do
        table.insert(self.m_rewardList, v)
    end
    self.m_tableViewRwd:reloadData()
end

function TutorialBossStage3:cellSizeForTable(tab, idx)
    if tab == self.m_tableView then
        return 510, 60
    else
        return 90, 90
    end
end

function TutorialBossStage3:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if tab == self.m_tableView then
        if not cell then
            cell = TutorialBossResourceCell:create()
        end
        cell:refreshCell(self.m_dataList[idx+1], idx)
    else
        if not cell then
            cell = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
        end
        cell:refreshCell(self.m_rewardList[idx+1], idx)
    end
    return cell
end

function TutorialBossStage3:numberOfCellsInTableView(tab, idx)
    if tab == self.m_tableView then
        return #self.m_dataList
    else
        return #self.m_rewardList
    end
end

function TutorialBossStage3:onClickGo()
    -- 前往
    local curPoint = self.bossModel:getBossDataByKey('curPoint')
    CCCommonUtilsForLua.jumpToTarget(11, tonumber(curPoint))
end

function TutorialBossStage3:onEnter()
    -- body
end

function TutorialBossStage3:onExit()
    -- body
end

------------宝箱cell----------
function TutorialBossResourceCell:create()
    local cell = TutorialBossResourceCell.new()
    CCBLoadFile('TutorialBossResourceCell', cell)
    cell:initView()
    return cell
end

function TutorialBossResourceCell:initView()
    self.m_lb4:setString(getLang('52567013'))
end

function TutorialBossResourceCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    -- npc列表 id pointId remainNum
    local pointId = info.pointId
    local point = WorldController:call("getPointByIndex", tonumber(pointId))
    local name = CCCommonUtilsForLua:getPropByIdGroup('field_resource', info.id, 'name')
    name = getLang(name)
    self.m_lblContent:setString(getLang('52567024', name, point.x..','..point.y))
end

function TutorialBossResourceCell:onClickJump()
    CCCommonUtilsForLua.jumpToTarget(11, self.m_info.pointId)
end

return TutorialBossStage3