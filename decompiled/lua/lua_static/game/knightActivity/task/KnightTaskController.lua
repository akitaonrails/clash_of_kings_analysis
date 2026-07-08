
---
local superClass = Drequire("game.knightActivity.KnightActControllerTemplate")
local KnightTaskController = class("KnightTaskController",superClass)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

local __instance = nil
function KnightTaskController:getInstance( )
    if __instance == nil then
        __instance = KnightTaskController.new()
    end
    return __instance
end

function KnightTaskController:purge( )
    self.super:purge()
    __instance = nil
end


--解析积分界面数据
function KnightTaskController:parsePanelData(data)
    --dump(data,"KnightTaskController:parsePanelData-----",10)
    if not self.taskXML then
        self.taskXML = {}
          local xmlData = CCCommonUtilsForLua:getGroupByKey("knight_activity_task")
           for k,v in pairs(xmlData or {}) do
                if not  self.taskXML[v.index] then
                     self.taskXML[v.index] = v
                end
                
            end
    end
    if data.panelInfo then
        data = data.panelInfo
    end
    if data.refresh then
        data = data.refresh
    end     
     
    if data.tasks then
        self.taskData = {msg = "KnightTaskLayer_refresh",task = {}}
       
        for i,v in ipairs(data.tasks) do
             
            local task = {}
            task.id = tostring(i) 
            task.rewardId = v.reward
            task.state = v.isReward
            task.progress = v.now
            task.target = v.limit
            task.addScore = v.score
          
            task.goItemId = self.taskXML[task.id].task_go
            task.goType =  self.taskXML[task.id].task_go_type
            task.dialog =  self.taskXML[task.id].dialog
            task.dialogParam =  string.split(self.taskXML[task.id].targetNum,",")
            task.getRewardFunc  = function ( ... )
                local act_index = self:getObjIndex()
                -- body
                utils.requestServer( 'knightArena.taskComplete', 
                {{"index",CCInteger:create(i-1)},
                {"type",CCInteger:create(tonumber(v.type))},
                {"subtype",CCString:create(v.subType or "")},
                {"subIndex",CCInteger:create(act_index)}}, nil, function ( tbl )
                    if tbl.rewards then
                        if next(tbl.rewards) ~= nil then
                           createTableFlyReward(tbl.rewards)
                        end
                    end
                    if tbl.refresh and tbl.refresh.processInfo then
                        self:parseScoreData(tbl.refresh)
                    end
                    self:parsePanelData(tbl.refresh)
                end)
            end
            table.insert(self.taskData.task,task)
           
        end
       
        self:setScoreValue(atoi(data.score))
       
        CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updatePanelData)
 
        CCSafeNotificationCenter:postNotification(self.taskData.msg)
    end
  
    

   
end


--返回积分面板节点
function KnightTaskController:getScoreViewNode(viewSize)
    local node = Drequire("game.knightActivity.task.KnightTaskScoreNode"):create(self,viewSize)
    return node
end

return KnightTaskController
