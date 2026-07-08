local VampireDefendRewardView = class("VampireDefendRewardView", PopupBaseView)

function VampireDefendRewardView:create()
    -- Drequire("game.NightCity.mainCity.VampireDefendRewardView_ui"):create(self, 1)
    CCLoadSprite:call("loadDynamicResourceByName", "NightCity_face")
    local view = VampireDefendRewardView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"NCTaskView.ccbi",1,nil,true,{
		"onClickClose"}
	)
    view:initView()
    return view
end

function VampireDefendRewardView:initView()
    registerTouchHandler(self)
    self.ui.m_mainBg:setVisible(false)
    self.ui.m_mainBg2:setVisible(false)
    self.ui.m_titleText:setString(getLang("52515249"))      -- 52515249=防守奖励

    self.m_ctrl = require("game.Vampire.VampireBossController").getInstance()
    self.m_data = self.m_ctrl:getBossInfoData()

    local rewardArr = string.split(self.m_data.reward, ";")
	GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)

    local tmp = string.split(self.m_data.reward, ";")
    local rewardTbl = {}
    local rewardArr = {}
    local beAll = true;
    for i, id in pairs(tmp) do
        if id ~= "" then
            rewardTbl[id] = true
            rewardArr[#rewardArr +1] = {
                id = id,
                index = i,
            }
        end
    end
    self.rewardTbl = rewardTbl
    self.rewardArr = rewardArr
    self:initTableView()
    self:setTableViewDataSource("m_listView", self.rewardArr)
end

function VampireDefendRewardView:initTableView()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_listView", "game.Vampire.VampireDefendRewardCell", 1, 6, "NCTaskCell")
end

function VampireDefendRewardView:setTableViewDataSource(tvName, data)
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function VampireDefendRewardView:onGetRwdDataBack( ref )
    if nil == ref then
        return
    end
    local id = ref:getCString()
    if self.rewardTbl[id] == nil then
        return
    end
    for i, info in pairs(self.rewardArr) do
        if id == info.id then
            dump(" onGetRwdDataBack ~~~~~~~ ")
            local cell = self.ui.m_listView:cellAtIndex(info.index - 1)
            if cell then
                cell:showReward()
            end
            break;
        end
    end
end

function VampireDefendRewardView:onEnter()
    registerScriptObserver(self, self.onGetRwdDataBack, MSG_GET_REWARD_DETAIL_BACK)
    -- registerScriptObserver(self, self.refreshRwd, MSG_GET_REWARD_DETAIL_BACK)
end

function VampireDefendRewardView:onExit()
    -- unregisterScriptObserver(self, "msg.nightCity.task")
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function VampireDefendRewardView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
		return true
	end
end

function VampireDefendRewardView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    self:call("closeSelf")
end

function VampireDefendRewardView:onClickClose()
    self:call("closeSelf")
end

return VampireDefendRewardView