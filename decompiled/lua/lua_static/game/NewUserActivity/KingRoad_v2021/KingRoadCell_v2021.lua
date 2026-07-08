--[[
    王者之路2021 - 界面-Cell
    KingRoadView_v2021
]]

local KingRoadCell_v2021 = class("KingRoadCell_v2021", cc.Layer)

function KingRoadCell_v2021:create(data)
    local view = KingRoadCell_v2021.new()
    Drequire("game.NewUserActivity.KingRoad_v2021.KingRoadCell_v2021_ui"):create(view)
    if view:initView(data) then
        return view
    end
    return false
end

function KingRoadCell_v2021:initView(data)
    CCLoadSprite:call("loadDynamicResourceByName", "HighTech_face")
    --[[
        index (int) 里程碑index
        rewardId (Sting)  奖励id
        status   (long)   里程碑状态，0-未达到领奖条件，1-达到条件能领奖，2-已领取奖励
        taskList (Array)  任务列表
            id (String)      任务的配置id
            type             任务类型
            process (long)       已完成的数量
            targetNum (long) 完成任务所需目标值

        config 里程碑配置
            id
            type  类型，0=王者之路，1=进阶之路
            title 里程碑名字
            position 显示位置，参照赛事中心表<glory_review>
            relation 节点连线相关，参照赛事中心表<glory_review>

        isCurrent  是否为当前里程碑
    ]]
    self.m_mileStone = data

    if self.m_mileStone.isCurrent then
        -- 当前里程碑需要加领主头像
        local lordPic = CCLoadSprite:createSprite(GlobalData:call("shared"):getProperty("playerInfo"):call("getPic"))    -- 领主头像
        if lordPic then
            self:addChild(lordPic)
            lordPic:setPositionY(40)
            lordPic:setScale(0.4)
        end
    end

    -- 刷新领奖状态

    
    return true
end

function KingRoadCell_v2021:onEnter()

end

function KingRoadCell_v2021:onExit()

end

function KingRoadCell_v2021:onClickCellBtn()
    if self.m_mileStone.status == 0 then
        -- 打开任务奖励信息
        local view = Drequire("game.NewUserActivity.KingRoad_v2021.KingRoadRewardView_v2021"):create(self.m_mileStone)
        PopupViewController:addPopupView(view)
    elseif self.m_mileStone.status == 1 then
        -- 领取奖励
        require("game.NewUserActivity.KingRoad_v2021.KingRoadController_v2021"):getMilestoneReward(self.m_mileStone.config.type, self.m_mileStone.index)
    else
        -- 164317=奖励已领取
        LuaController:flyHint("", "", getLang("164317"))
    end
end

return KingRoadCell_v2021
