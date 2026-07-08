--[[ 
    领主试炼任务单元格
    2019.8.28   Awen
 ]]
local BattlePassTaskCell = class("BattlePassTaskCell", function () return CCTableViewCell:new() end)
local BattlePassController = require("game.activity.battlepass6.BattlePassController").getInstance()

function BattlePassTaskCell:create()
	local cell = BattlePassTaskCell.new()
    Drequire("game.activity.battlepass6.BattlePassTaskCell_ui"):create(cell)
    return cell	
end
	
function BattlePassTaskCell:refreshCell(info, idx)
    self.taskId = info.taskId
    self.jump_type = info.jump_type
    self.jumpTarget = info.jumpTarget
    self.v_rewardId = info.rewardId

    -- 积分
    self.ui.m_labelPoint:setString(info.point)
    -- 描述
    self.ui.m_labelDes:setString(getLang(info.dialog, info.target))
    -- 进度
    self.ui.m_labelProcess:setString(getLang("133266", info.process, info.target))  --133266=进度:{0}/{1}

    -- 按钮
    self.ui.m_btnGo:setVisible(info.process < info.target)
    self.ui.m_btnGet:setVisible(info.process >= info.target)
    self.ui.m_btnGet:setEnabled(not info.isreward)
    -- 164234=领取  164236=已领取
    local rewardBtnTile = info.isreward == true and getLang("164236") or getLang("164234")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, rewardBtnTile)

    -- 奖励
    self:setReward()
end

function BattlePassTaskCell:setReward()
    if self.v_rewardId then
        local rewards = GlobalData:call("getCachedRewardData", tostring(self.v_rewardId))
        rewards = arrayToLuaTable(rewards)
        if rewards and #rewards > 0 then
            self.ui:setTableViewDataSource("m_tableView", rewards)
        else
            GlobalData:call("requestRewardData", self.v_rewardId)
        end
    end
end

function BattlePassTaskCell:onEnter(  )
    local function onGetRewardDetailBack(ref)
        local rewardId = ""
        if ref then rewardId = ref:getCString() end
        if self.v_rewardId and self.v_rewardId == rewardId then
          self:setReward()
        end
    end
    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
end

function BattlePassTaskCell:onExit(  )
  CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

-- 点击领取
function BattlePassTaskCell:onClickBtnGet()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.taskId), "taskId")
    CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_getTaskReward",dict)
end

-- 点击前往
function BattlePassTaskCell:onClickBtnGo()	
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.jump_type,self.jumpTarget)
end

return BattlePassTaskCell