--[[ 
	试炼宝箱奖励预览界面
	2019.8.27	Awen
 ]]
local BattlePassBoxPreViewNew = class("BattlePassBoxPreViewNew", function() return PopupBaseView:create() end)
local BattlePassController = BattlePassControllerNew.getInstance()

function BattlePassBoxPreViewNew.create()
    local view = BattlePassBoxPreViewNew.new()
    Drequire("game.activity.battlepass6.BattlePassBoxPreView_ui"):create(view, 0)
    registerTouchHandler(view)
    view:setTouchEnabled(true)
    if view:initView() then return view end
end
 
function BattlePassBoxPreViewNew:initView( )
    CCLoadSprite:call("loadDynamicResourceByName", "57394_face")

    self.v_xmlData = {}
    for k,v in pairs(CCCommonUtilsForLua:getGroupByKey("battlepass_box_rate") or {}) do
        self.v_xmlData[v.item] = {order = v.group_index, rate = v.rate}
    end

    self:setData()
    return true
end

function BattlePassBoxPreViewNew:setData()
    self.v_data = {}

    local _temp = {
        {title = "660043", icon = "PlayerInsignia_Gold", rewardId = BattlePassController.grandPrizeId},     --660043=极其稀有(5%部分掉落)
        {title = "660044", icon = "PlayerInsignia_Silver", rewardId = BattlePassController.seniorRewardId}, --660044=稀有奖励(20%部分掉落)
        {title = "660045", icon = "PlayerInsignia_stone", rewardId = BattlePassController.commonRewardId},  --660045=普通奖励(100%全部掉落)
    }

    for _,v in ipairs(_temp or {}) do
        table.insert(self.v_data, {title = v.title, icon = v.icon})
        local rewards = GlobalData:call("getCachedRewardData", tostring(v.rewardId))
        rewards = arrayToLuaTable(rewards)
        local tempFlag = {}
        
        if self.v_xmlData then
            for _,vv in ipairs(rewards or {}) do
                if self.v_xmlData[vv.value.id] then
                    vv.order = self.v_xmlData[vv.value.id].order
                    vv.rate = self.v_xmlData[vv.value.id].rate
                end
                if not tempFlag[vv.value.id] then
                    tempFlag[vv.value.id] = 1
                else
                    vv.delete = 1
                end
            end
            table.sort(rewards, function(a, b)
                return atoi(a.order) < atoi(b.order)
            end)
        end

        for _,v in ipairs(rewards or {}) do
            if not v.delete then
                table.insert(self.v_data, v)
            end
            
        end
    end

    self.ui:setTableViewDataSource("m_tableView", self.v_data)
end

function BattlePassBoxPreViewNew:cellSizeForTable(tab, idx)
    if self.v_data and self.v_data[idx+1].title then
        return 560,60
    else
        return 560,100
    end
end

function BattlePassBoxPreViewNew:onEnter(  )
    local function onGetRewardDetailBack(ref)
        local rewardId = ""
        if ref then rewardId = ref:getCString() end
        if (BattlePassController.commonRewardId and BattlePassController.commonRewardId == rewardId)
            or (BattlePassController.grandPrizeId and BattlePassController.grandPrizeId == rewardId)
            or (BattlePassController.seniorRewardId and BattlePassController.seniorRewardId == rewardId)
        then
            self:setData()
        end
    end
    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
end

function BattlePassBoxPreViewNew:onExit(  )
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function BattlePassBoxPreViewNew:onClickBtnClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removePopupView", self)
end

function BattlePassBoxPreViewNew:onTouchBegan(x, y)
    if touchInside(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function BattlePassBoxPreViewNew:onTouchMoved(x, y)
end

function BattlePassBoxPreViewNew:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return BattlePassBoxPreViewNew