

KingdomMilepostController = class("KingdomMilepostController")
_KingdomMilepostController = nil

-- 文档：https://elex-work.feishu.cn/docx/doxcnJy8LDTwKV75ESryESKZwAc
-- UE: https://pixso.cn/app/editor/Jstn-dg7HwQre_nSPbvnwQ
-- dialog: https://elex-work.feishu.cn/sheets/shtcntQNc5X0iuZP5KSC3b2E6Yd
-- 总开关：kingdom_milestone  <ItemSpec id="kingdom_milestone" online="close" test="all" version="7.42" pf="all"/><!--王国里程碑-->
-- 阶段表	kingdom_milestone_main
-- 任务表	kingdom_milestone_sub

function KingdomMilepostController.getInstance()
    if  nil == _KingdomMilepostController then 
        _KingdomMilepostController = KingdomMilepostController.new() 
        -- CCLoadSprite:call("loadDynamicResourceByName", "KingdomMile_face")
        cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/KingdomMile_face.plist')

    end
    return _KingdomMilepostController
end

function KingdomMilepostController:ctor()
    self.openIcon = false
    self.model = Drequire("game.KingdomMilepost.KingdomMilepostModel"):create()
    self.cmd = Drequire("game.KingdomMilepost.KingdomMilepostCmd"):create(self)
end

function KingdomMilepostController:isOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("kingdom_milestone") 
end

function KingdomMilepostController:InitItemWithLogin(dict)
    if dict == nil then
		return
	end
    self.iconEndLeftTime =  dict:valueForKey("new_kingdomtask_iconshow"):doubleValue() / 1000 - getTimeStamp()
    local item = dict:valueForKey("new_kingdomtask_show"):boolValue()
	if item then 
		self.openIcon = item
        KingdomMilepostController.getInstance():reqNetData()
	end
end

-- 如果开关打开，发起网络请求，根据网络数据包判定，是否显示icon入口
function KingdomMilepostController:checkIcon()
    if self:isOpen() and self.openIcon and self.iconEndLeftTime > 0 then
        self:tryCreateIcon()
    end
end

--这个开关判断是给 荣誉墙 入口用的
function KingdomMilepostController:isOpenIcon()
    return self:isOpen() and self.openIcon
end

function KingdomMilepostController:getIconConfig()
	return { iconName = "game.KingdomMilepost.KingdomMilepostIcon", iconType = 6, order = 0, alone = 1}
end

function KingdomMilepostController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function KingdomMilepostController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "destroy"}) 
end

function KingdomMilepostController:showView()
    self.view = Drequire("game.KingdomMilepost.view.KingdomMilepostView"):create()
    PopupViewController:addPopupInView(self.view)

    --这里从服务器拉取数据
    KingdomMilepostController.getInstance():reqNetData()
end

-- function KingdomMilepostController:initDataFromNet(netData)
--     -- 接到了网络数据，看是否可以打开icon入口
--     self.model:initDataFromNet(netData)
--     -- 这里应该对是否有入口进行判定
--     -- self:tryCreateIcon()
-- end

function KingdomMilepostController:reqNetData()
    self.cmd:reqData(true)
end

function KingdomMilepostController:updateDataFromNet(netData)
    -- 拿到网络数据，刷新model，然后从model取出ui数据给视图
    self.model:updateDataFromNet(netData)
    if self.view ~= nil then 
        local viewData = self.model:getUIData()
        if viewData ~= nil then 
            self.view:updateData(viewData)
            self:showFinish()
        end
    end
end

function KingdomMilepostController:showGainPanel(stage)
    --stage参数暂时用不上，这个限时增益 是获取的所有阶段的数据
    local view = Drequire("game.KingdomMilepost.gain.KingdomMilepostGainView"):create(self.model:getGainUIData())
    PopupViewController:addPopupView(view)
end

function KingdomMilepostController:showTaskDetails(taskId, getRewardCallback)
    --根据任务id ，取出数据，然后弹出任务详情面板
    local data = self.model:getTaskDetailsUIData(taskId)
    local view = Drequire("game.KingdomMilepost.details.KingdomMilepostTaskDetails"):create(data, getRewardCallback)
    PopupViewController:addPopupView(view)
end

function KingdomMilepostController:showStageReward(stage)
    local data = self.model:getStageUIDataWithStage(stage)
    local view = Drequire("game.KingdomMilepost.stagereward.KingdomMilepostStageRewardView"):create(data)
    PopupViewController:addPopupView(view)
end

function KingdomMilepostController:showFinish()
    --这里逻辑是 判断当前阶段的 上一个阶段是否领奖， 如果未领奖，同时也没有弹出过，则弹出。
    local prevStage = self.model:findPrevStage()
    if prevStage ~= nil and prevStage.rewardStatus == 1 then 
        local saveStage = cc.UserDefault:getInstance():getIntegerForKey("KingdomMilepostFinishStage", 0)
        if saveStage ~= tonumber(prevStage.stage) then 
            self.view:GotoPageWithNum(tonumber(prevStage.stage))
            cc.UserDefault:getInstance():setIntegerForKey("KingdomMilepostFinishStage", tonumber(prevStage.stage))
            local view = Drequire("game.KingdomMilepost.finish.KingdomMilepostFinish"):create(prevStage)
            PopupViewController:addPopupView(view)
        end
    end
end

function KingdomMilepostController:getReqGetReward(stage, taskId, uiCallback)
    self.cmd:reqGetReward(stage, taskId, uiCallback)
end

function KingdomMilepostController:getReqGetStageReward(stage, uiCallback)
    self.cmd:reqGetReward(stage, nil, uiCallback)
end

function KingdomMilepostController:onReqGetReward(tbl, uiCallback)
    if tbl.taskId == nil then 
        self.model:stageRewardGetted(tbl.stage)
        if self.view ~= nil then 
            self.view:SetStageRewardGetted(tbl.stage)
        end
    else 
        self.model:subTaskRewardGetted(tbl.taskId)
    end
    if uiCallback ~= nil then 
        uiCallback()
    end
    createTableFlyReward(tbl.rewardArray)
end

function KingdomMilepostController:reqRankData(taskType, taskId, callback)
    --判断通过taskId判断活动是否结束，如果过期了，取排行记录
    local taskData = self.model:getTaskDetailsUIData(taskId)
    if taskData.leftTime <= 0 then 
        --活动结束
        self.cmd:reqRankInfo(taskType, callback)
        return
    end

    if taskType == "33" then 
        self.cmd:reqPlayerRankData(callback)
        return
    end
    if taskType == "34" then 
        self.cmd:reqAllianceRankData(callback)
        return
    end
end

function KingdomMilepostController:prevStageHasReward(stage)
    return self.model:hasRewardWithStageLeftOrRight(stage,-1)
end

function KingdomMilepostController:nextStageHasReward(stage)
    return self.model:hasRewardWithStageLeftOrRight(stage,1)
end

function KingdomMilepostController:hasCanGetReward()
    if self.model == nil then return false end
    return self.model:hasCanGetReward()
end