--@Description: 骑士活动各个子活动基类
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-28 18:59:57

local KnightActControllerTemplate = class("KnightActControllerTemplate")
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

function KnightActControllerTemplate:ctor( )
    -- dump("hxq KnightActControllerTemplate:ctor")
    CC_SYNTHESIZE(self,"t_index","ObjIndex",-1)      --索引 -1/无效值
    CC_SYNTHESIZE(self,"t_type","ObjType",-1)        --类型
    CC_SYNTHESIZE(self,"t_id","ObjId","")            --id
    CC_SYNTHESIZE(self,"t_titleName","ObjName","")   --标题
    CC_SYNTHESIZE(self,"t_iconName","IconName","")   --icon     
    CC_SYNTHESIZE(self,"t_startTime","StartTime",0)  --开始时间
    CC_SYNTHESIZE(self,"t_endTime","EndTime",0)      --结束时间
    CC_SYNTHESIZE(self,"t_progressData","ProgressData",nil) --进度条奖励
    CC_SYNTHESIZE(self,"t_scoreValue","ScoreValue",0)      --进度条当前积分
    CC_SYNTHESIZE(self,"t_opening","Opening",false)  --当前是否进行中
    CC_SYNTHESIZE(self,"t_npctext","Npctext","")     --npc对话dialog
    CC_SYNTHESIZE(self,"t_k1","k1","")               --k1
    CC_SYNTHESIZE(self,"t_k2","k2","")               --k2
    CC_SYNTHESIZE(self,"t_k3","k3","")               --k3
    CC_SYNTHESIZE(self,"t_k4","k4","")               --k4
    CC_SYNTHESIZE(self,"t_faqId","FaqId","")         --faqId
    CC_SYNTHESIZE(self,"t_leftSoldierIds","LeftSoldierIds",nil)           --leftSoldierIds
    CC_SYNTHESIZE(self,"t_rightSoldierIds","RightSoldierIds",nil)         --rightSoldierIds
    self.t_hasReward = false     --是否显示小红点
end
---------------------------必须实现的接口 START---------------------
function KnightActControllerTemplate:getInstance( )
    --overwrite me!!!!
end

--打开主界面
function KnightActControllerTemplate:openMainView()
    --overwrite me!!!!
end

function KnightActControllerTemplate:parsePanelData(data)
    -- dump("hxq KnightActControllerTemplate:parsePanelData")
    
end

--积分面板上的节点
function KnightActControllerTemplate:getScoreViewNode(viewSize)
    --overwrite me!!!!
end

---------------------------必须实现的接口 END------------------------
--请求积分面板信息
function KnightActControllerTemplate:reqPanelBaseData( )    
    if -1 ~= self:getObjType() and -1 ~= self:getObjIndex() then
        local stage = require("game.knightActivity.KnightActivityController"):getInstance():getStage()
        local index = self:getObjIndex()
        utils.requestServer(KnightActConstData.COMMAND.openPanel, {{"stage",CCInteger:create(stage)},{"index",CCInteger:create(index)}}, nil, 
        function(data)
            -- dump(data,"hxq KnightActConstData.COMMAND.openPanel data is ")            
            self:parseScoreData(data)            
            self:parsePanelData(data)   --处理逻辑都派发到各个子类中去            
            --处理完成通知刷新
            CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updatePanelData)
        end)
    end
end

--获取icon图片精灵
function KnightActControllerTemplate:getObjIcon()
    local spr = utils.getSafeSprite(self:getIconName(),"monthcard_icon.png")
    return spr
end

--检查是否开启
function KnightActControllerTemplate:checkOpen()
    --overwrite me!!!! if not? return opening
    return self:getOpening()
end

--解析xml配置
function KnightActControllerTemplate:parseXMLData(data)
    if table.isNilOrEmpty(data) then
        return
    end
    if data.name then
        self:setObjName(getLang(data.name))
    end

    if data.icon then
        self:setIconName(data.icon)
    end

    if data.npctext then
        self:setNpctext(getLang(data.npctext))
    end

    if data.k1 then
        self:setk1(data.k1)
    end

    if data.k2 then
        self:setk2(data.k2)
    end
    
    if data.k3 then
        self:setk3(data.k3)
    end

    if data.k4 then
        self:setk4(data.k4)
    end

    if data.faqid then
        self:setFaqId(data.faqid)
    end
    
    if not string.isNilOrEmpty(data.rightSoldierIds) then
        self:setRightSoldierIds(string.split(data.rightSoldierIds,";"))
    end

    if not string.isNilOrEmpty(data.leftSoldierIds) then
        self:setLeftSoldierIds(string.split(data.leftSoldierIds,";"))
    end
end

--解析服务器配置数据
function KnightActControllerTemplate:parseServerData(data)
    if data.opening then        
        self:setOpening(tonumber(data.opening)==1)  
    end

    if data.type then
        self:setObjType(tonumber(data.type))
    end

    if data.configId then
        self:setObjId(data.configId)
    end

    if data.index then
        self:setObjIndex(tonumber(data.index))
    end

    if data.startTime then
        self:setStartTime(tonumber(data.startTime)/1000)
    end

    if data.endTime then
        self:setEndTime(tonumber(data.endTime)/1000)
    end
    if not string.isNilOrEmpty(data.hasReward) then
        self.t_hasReward = data.hasReward == "1"
    end
end

--解析积分面板数据
function KnightActControllerTemplate:parseScoreData(tbl)
    self:setProgressData(nil)
    --积分数据
    if not tbl.processInfo or not tbl.processInfo.process then
        return
    end
    local data = tbl.processInfo.process
    --积分进度条奖励，数据处理
    local progressData = {}
    local _process = nil

    local maxScore = atoi(data[#data].need)
    for k,v in ipairs(data) do              
        local _targetNum = tonumber(v.need)
        _process = tonumber(v.now)
        local _state = 0        
        if atoi(v.state) == 1 then
            _state = "1"
        else
            _state = _process >= _targetNum and "2" or "0"
        end
        local _rewardId = v.rewardId
        local _rewardIndex = k - 1
        table.insert(progressData,{
            reward = _rewardId, 
            state = _state, 
            target = _targetNum, 
            rewardIndex = _rewardIndex, 
            curPro = _process, 
            maxPro = maxScore+1
        })
    end
    self:setScoreValue(atoi(_process))
    local function sortfunc(a,b)
        return tonumber(a.target) < tonumber(b.target) 
    end

    if progressData and #(progressData) > 0 then
        table.sort(progressData, sortfunc)
        local len = #(progressData)
        for i = 1, len do --插入bottom数据
            progressData[i].getRewardFunc = function()
                self:reqGetProgressRwd(progressData[i].rewardIndex)
            end
            if i == 1 then
                progressData[1].bottom = "0"
            else
                progressData[i].bottom = progressData[i - 1].target
            end
        end
    end
    self:setProgressData(progressData)
end

--领取积分进度条上的奖励
function KnightActControllerTemplate:reqGetProgressRwd(processIndex)
    local stage = require("game.knightActivity.KnightActivityController"):getInstance():getStage()
    local index = self:getObjIndex()
    utils.requestServer(KnightActConstData.COMMAND.getProgressRwd, {{"stage",CCInteger:create(stage)},{"index",CCInteger:create(index)},{"processIndex",CCInteger:create(processIndex)}}, nil, 
        function(data)
            local rewardArr = data.reward
            if rewardArr then
                GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(rewardArr), true)
            end
            local t = self:getProgressData()
            t[processIndex+1].state = "1"
            local count = 0
            for k,v in pairs(t) do
                if v.state == "2" then
                    count  = count + 1
                end
            end
            self.t_hasReward = count > 0
            CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updateRedDotNum)          
        end)    
end

--各个子活动上小红点是否显示
function KnightActControllerTemplate:getRedDotNum( )
    local num = self.t_hasReward and 1 or 0
    return num
end

--清理数据
function KnightActControllerTemplate:purge()    

end

return KnightActControllerTemplate
