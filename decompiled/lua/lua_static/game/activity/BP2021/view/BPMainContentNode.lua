-- @Author: yanwei
-- @Date: 2021-12-20 16:12:19
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-20 16:12:19
-- 主界面中间部分
local BPMainContentNode = class('BPMainContentNode', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')
function BPMainContentNode:create(activityId, conSize)
    local node = BPMainContentNode.new()
    CCBLoadFile('BPMainContentNode', node, conSize)
    node:initView(activityId)
    return node
end

function BPMainContentNode:initView(activityId)
    self.m_activityId = activityId
    self.control = BPActivityController:getInstance()
    self.bpModel = self.control:getBPModel()
    self.m_listData = {}
    self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self})
    self.missionIds = {}
    self.m_allRwdNum = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config","bp_receive_config","k1"))
end

function BPMainContentNode:updateView(groupId)
    self.m_groupId = groupId
    self.m_unLockInfo = self.bpModel:getUnLockInfoByGroup(self.m_activityId, groupId)
    self.m_listData = self.bpModel:getActivityTasksByGroup(self.m_activityId, self.m_groupId)

    local status_1_list = {}
    local status_2_list = {}
    local status_3_list = {}
    for k, v in pairs(self.m_listData) do
        local status = self.bpModel:getTaskStates(v, self.m_unLockInfo)
        local st = 0
        for i = 1, #status do
            -- 1不可领取 2可领取 3已领取
            if status[i] == 1 then
                st = 1
                break
            end
            if status[i] == 2 then
                st = 2
                break
            end
            if status[i] == 3 then
                st = 3
            end
        end
        if st == 1 then 
            table.insert(status_1_list, v)
        end
        if st == 2 then
            table.insert(status_2_list, v)
        end
        if st == 3 then 
            table.insert(status_3_list,v)
        end
    end
    self.m_listData = {}
    table.append(self.m_listData, status_2_list)
    table.append(self.m_listData, status_1_list)
    table.append(self.m_listData, status_3_list)

    self.missionIds = {}
	for k=1, #status_2_list do
		if k > self.m_allRwdNum then 
			break 
		else 
			self.missionIds[k] = tostring(status_2_list[k].taskId)
		end
	end


    
    if tostring(self.m_activityId)  == "57680" and self.m_groupId == 3 then 
        
        local isReceived1 = true 
        local isReceived2 = true 

        for k, v in pairs(self.m_listData) do
            local status = self.bpModel:getTaskStates(v, self.m_unLockInfo)
            for i = 1, #status do
                if i == 2  then 
                    if status[i] == 3 then 
                        isReceived1 = isReceived1 and true 
                    else 
                        isReceived1 = isReceived1 and false  
                    end 
                elseif i == 3 then 
                    if status[i] == 3 then 
                        isReceived2 = isReceived2 and true 
                    else 
                        isReceived2 = isReceived2 and false  
                    end 

                end 
            end 
        end 

        if isReceived1 then 
            self.m_unLockInfo[1].buy = true 
        end 

        if isReceived2 then 
            self.m_unLockInfo[2].buy = true 
        end 

    end 
    Utils.reloadData(self.m_tableView)
end

function BPMainContentNode:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.activity.BP2021.view.BPMainTaskCell'):create()
    end
    cell:refreshCell(self.m_listData[idx+1], idx, self.m_unLockInfo)
    return cell
end

function BPMainContentNode:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function BPMainContentNode:cellSizeForTable(tab, idx)
    return 640, 177
end

return BPMainContentNode