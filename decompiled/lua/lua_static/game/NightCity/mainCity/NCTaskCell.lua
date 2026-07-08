local NCTaskCell = class("NCTaskCell", cc.TableViewCell)

local TASK_STATE =
{
    INCOMPLETE = 0,
    COMPLETE = 1,
    RECEIVED = 2,
}

function NCTaskCell:create()
    local cell = NCTaskCell.new()
    Drequire("game.NightCity.mainCity.NCTaskCell_ui"):create(cell, 0)
    return cell
end

function NCTaskCell:ctor()
    self.ctrl = require("game.NightCity.control.NCTaskController").getInstance()
end

function NCTaskCell:refreshCell(info, idx)
    self.info = info
   
    if not self.info.type then
        self.info.type = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "night_city_task", info.taskId, "type"))
        self.info.dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "night_city_task", info.taskId, "dialog")
        self.info.goType = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "night_city_task", info.taskId, "goType"))
        self.info.goItemId = CCCommonUtilsForLua:call("getPropByIdGroup", "night_city_task", info.taskId, "goItemId")
    end
   
    --1.主线 2.支线
    if self.info.type == 1 then
        self.ui.m_trunkSp:setVisible(true)
        self.ui.m_branchSp:setVisible(false)
    else
        self.ui.m_trunkSp:setVisible(false)
        self.ui.m_branchSp:setVisible(true)
    end

    local dColor = "888888FF"
    local nColor = "FF2323FF"
    if atoi(self.info.state) == TASK_STATE.INCOMPLETE then
        self.ui.m_gotoBtn:setVisible(true)
        self.ui.m_rwdBtn:setVisible(false)
        self.ui.m_receivedSp:setVisible(false)
        self.ui.m_gotoBtn:setSwallowsTouches(false)

        dColor = "888888FF"
        nColor = "FF2323FF"
    elseif atoi(self.info.state) == TASK_STATE.COMPLETE then
        self.ui.m_rwdBtn:setVisible(true)
        self.ui.m_rwdBtn:setEnabled(true)
        self.ui.m_gotoBtn:setVisible(false)
        self.ui.m_receivedSp:setVisible(false)
        self.ui.m_rwdBtn:setSwallowsTouches(false)

        dColor = "FFFFFFFF"
        nColor = "FFEEA9FF"
    else
        self.ui.m_rwdBtn:setVisible(false)
        self.ui.m_gotoBtn:setVisible(false)
        self.ui.m_receivedSp:setVisible(true)

        dColor = "888888FF"
        nColor = "888888FF"
    end

    local desc = getLang(self.info.dialog, self.info.targetNum)
    local numStr = getLang("101284", self.info.num, self.info.targetNum)
    local rt = {'<s 16><c ', dColor, '>', desc, '<c ', nColor, '>', numStr}
    local rich = table.concat(rt, "")
    replaceRichText(self.ui.m_descText, rich, 666)

    local rwd = GlobalData:call("getCachedRewardData", self.info.taskReward)
    if rwd then self:showReward() end
end

local internal = 68
function NCTaskCell:showReward()
    if self.showRwdId == self.info.taskReward then return end

    self.ui.m_rwdNode:removeAllChildren()

    local rwd = GlobalData:call("getCachedRewardData", self.info.taskReward)
    local rwdData = arrayToLuaTable(rwd)
    if #rwdData == 0 then return end

    local rewardItems = {}
    for _, rwd in ipairs(rwdData or {}) do
        if rwd.type == "7" then
            rwd.value.type = 0
            table.insert(rewardItems, rwd.value)
        elseif rwd.type == "14" then
            rwd.value.type = 1
            table.insert(rewardItems, rwd.value)
        end
    end

    local num = table.getn(rewardItems)
    local startX = 30

    for index, reward in ipairs(rewardItems) do 
        local node = getRewardItemNode(reward, 58, true)
        node:setPositionX(startX)

        local bg = CCLoadSprite:call("createSprite", "BG_zhuangbeiwaikuang.png")
        bg:setPositionX(startX)

        CCCommonUtilsForLua:setSpriteMaxSize(bg, 58, true)
        self.ui.m_rwdNode:addChild(bg)
        self.ui.m_rwdNode:addChild(node)

        startX = startX + internal
    end

    self.showRwdId = self.info.rewardId
end

function NCTaskCell:onClickReward()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ctrl:getReward(self.info.taskId)
    self.ui.m_rwdBtn:setEnabled(false)
end

function NCTaskCell:onClickGoto()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    CCCommonUtilsForLua.jumpToTarget(self.info.goType, self.info.goItemId)
end

return NCTaskCell