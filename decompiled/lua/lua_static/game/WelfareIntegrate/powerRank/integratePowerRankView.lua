--[[ 
    傲视群雄-新服战力排行榜活动界面
    2019.8.8   Awen
 ]]
local integratePowerRankView = class("integratePowerRankView", function() return cc.Layer:create() end)
integratePowerRankView.__index =  integratePowerRankView

function integratePowerRankView:create(viewSize)
    local view = integratePowerRankView.new()
    Drequire("game.WelfareIntegrate.powerRank.integratePowerRankView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function integratePowerRankView:initView(viewSize)
    Dprint("integratePowerRankView:initView+++")
    CCLoadSprite:call("doResourceByCommonIndex", 3, true)
	CCLoadSprite:call("loadDynamicResourceByName", "overview_icons_face")
    CCLoadSprite:call("loadDynamicResourceByName", "medal")

    self.v_controller = require("game.WelfareIntegrate.powerRank.PowerRankController").getInstance()

    local _adFrame = CCLoadSprite:call("getSF", "powersort_ad.png")
    if _adFrame then
        self.ui.m_sprAd:setSpriteFrame(_adFrame)
    end

    self:dealSwitchAndUI()

    self:changeTab(1)
    return true
end

function integratePowerRankView:dealSwitchAndUI()
    if not CCCommonUtilsForLua:isFunOpenByKey("newserver_power_rank_taskonly") then
        return
    end

    self.ui.m_btnInfo:setVisible(false)
    self.ui.m_btnTab1:getParent():setVisible(false)
    local height = self.ui.m_btnTab1:getContentSize().height
    self.ui.m_nodeTitle:getParent():setPositionY(self.ui.m_nodeTitle:getParent():getPositionY() + height)
end

-- 切换页签
function integratePowerRankView:changeTab(index)
    if self.v_tabIndex == index then
        return
    end
    self.v_tabIndex = index

    self.ui.m_btnTab1:setEnabled(1 ~= self.v_tabIndex)
    self.ui.m_btnTab2:setEnabled(2 ~= self.v_tabIndex)
    self.ui.m_nodeTitle:setVisible(1 == self.v_tabIndex)
    self.ui.m_tableView1:setVisible(1 == self.v_tabIndex)
    self.ui.m_nodeRank:setVisible(2 == self.v_tabIndex)
    if 2 == self.v_tabIndex then
        self:updateRank()
    end
end

-- 更新任务
function integratePowerRankView:updateTask()
    local _data = self.v_controller:getTaskData()
    if _data and _data.items then
        -- dump(_data.items, 'integratePowerRankView:updateTask')
        self:updateTime()
        self.ui:setTableViewDataSource("m_tableView1", _data.items)
    end
end

-- 更新排行榜
function integratePowerRankView:updateRank()
    if self.ui.m_nodeRank:getChildrenCount() == 0 then
        local configLocal = {
			name = "new_server_power",
			id = "35366009"
		}
        local _layer = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
                configLocal.id, configLocal.name, self.ui.m_nodeRank:getContentSize()
            )

        self.ui.m_nodeRank:addChild(_layer)
    end
end

-- 更新时间
function integratePowerRankView:updateTime()
    local _data = self.v_controller:getTaskData()
    if _data then
        local _stamp = getTimeStamp()
        Dprint('integratePowerRankView:updateTime', _stamp, _data.resetTime, _data.endTime)
        if _data.endTime >= _stamp then
            self.ui.m_labelStamp:setString(format_time(_data.endTime - _stamp))
        end
        -- if _data.resetTime >= _stamp then
            -- 663506=任务重置倒计时:{0}
            -- self.ui.m_labelRest:setString(getLang("663506", format_time(_data.resetTime - _stamp)))
        -- end
    end
end

function integratePowerRankView:onEnter()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false)
    registerScriptObserver(self, self.updateTask, "integratePowerRankView:updateTask")
    registerScriptObserver(self, self.updateRank, "integratePowerRankView:updateRank")
    self.v_controller:reqTaskData()
end

function integratePowerRankView:onExit()
    unregisterScriptObserver(self, "integratePowerRankView:updateTask")
    unregisterScriptObserver(self, "integratePowerRankView:updateRank")
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

-- 点击信息
function integratePowerRankView:onClickBtnInfo( )
    Dprint("integratePowerRankView:onClickBtnInfo") 
    local params = {}
    params.title = getLang("102271")
    params.info = getLang("663515") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

-- 点击战力提升
function integratePowerRankView:onClickBtnTab1()
    Dprint('integratePowerRankView:onClickBtnTab1')
    self:changeTab(1)
end

-- 点击提升排行
function integratePowerRankView:onClickBtnTab2()
    Dprint('integratePowerRankView:onClickBtnTab2')
    self:changeTab(2)
end

return integratePowerRankView