local VampireDefendRewardCell = class("VampireDefendRewardCell", cc.TableViewCell)

local TASK_STATE =
{
    INCOMPLETE = 0,
    COMPLETE = 1,
    RECEIVED = 2,
}

function VampireDefendRewardCell:create()
    local view = VampireDefendRewardCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"NCTaskCell.ccbi",1,nil,true,{
		"onClickClose"}
	)
    view:initView()
    return view
end

function VampireDefendRewardCell:ctor()
    -- self.ctrl = require("game.NightCity.control.NCTaskController").getInstance()
end

function VampireDefendRewardCell:initView()
    self.ui.m_trunkSp:setVisible(false)
    self.ui.m_branchSp:setVisible(false)
    self.ui.m_rwdBtn:setVisible(false)
    self.ui.m_gotoBtn:setVisible(false)
    self.ui.m_rwdNode:setPositionX(30)
    self.ui.m_descText:setColor(cc.c3b(255, 255, 255))
    self.ui.m_descText:setPositionX(30)
end

function VampireDefendRewardCell:refreshCell(info, idx)
    self.info = info
    self.ui.m_descText:setString(getLang("52515250", tostring(self.info.index)))
    
    local rwd = GlobalData:call("getCachedRewardData", self.info.id)
    if rwd then 
        local rwdData = arrayToLuaTable(rwd)
        self:showReward(rwdData) 
    end
end

local internal = 68
function VampireDefendRewardCell:showReward(rwdData)
    if self.showRwdId == self.info.id then
        return 
    end
    self.ui.m_rwdNode:removeAllChildren()

    if rwdData == nil then
        local rwd = GlobalData:call("getCachedRewardData", self.info.id)
        rwdData = arrayToLuaTable(rwd)
    end
    if #rwdData == 0 then 
        return 
    end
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

    self.showRwdId = self.info.id
end

function VampireDefendRewardCell:onClickGoto()
    -- CCCommonUtilsForLua.jumpToTarget(self.info.goType, self.info.goItemId)
end

return VampireDefendRewardCell