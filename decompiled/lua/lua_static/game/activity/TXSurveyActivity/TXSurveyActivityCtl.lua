--腾讯问卷活动 控制（单例 + 入口判定 / 打开问卷）
local TXSurveyActivityCtl = class("TXSurveyActivityCtl")

local _TXSurveyActivityCtlInstance = nil

function TXSurveyActivityCtl.getInstance()
    if not _TXSurveyActivityCtlInstance then
        _TXSurveyActivityCtlInstance = TXSurveyActivityCtl.new()
    end
    return _TXSurveyActivityCtlInstance
end

function TXSurveyActivityCtl:ctor()
    self.activityId = "57782"
    self.funOpenKey = "txSurveyActivity_open"
    self.isGetReward = true
    self.neverShowKey = "txSurveyActivity_neverShow"
end

---默认打开，便于调UI和逻辑
function TXSurveyActivityCtl:check()
    
    if isCrossServerNow() then
        return false
    end
    if not CCCommonUtilsForLua:isFunOpenByKey(self.funOpenKey) then
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    if not open then
        return false
    end
    CCLoadSprite:call("loadDynamicResourceByName", "SevenDayReward_face")

    local id = self:getConfigData().survey_id
    self:reqSurveyData(id)
   
    return true 
end

---本地持久化：是否已被用户标记为不再展示
function TXSurveyActivityCtl:isNeverShow()
    local ccud = cc.UserDefault:getInstance()
    return ccud:getBoolForKey(self.neverShowKey, false)
end

function TXSurveyActivityCtl:markNeverShow()
    local ccud = cc.UserDefault:getInstance()
    ccud:setBoolForKey(self.neverShowKey, true)
    ccud:flush()
end

---是否显示入口图标
function TXSurveyActivityCtl:shouldShowEntranceIcon()
    if self:isNeverShow() then
        return false
    end
    if self.isGetReward == false then
        return false
    end
    return true
end


----主UI ICON----
function TXSurveyActivityCtl:checkIcon()
    if self:check() then
        self:tryCreateIcon()
    end
end

function TXSurveyActivityCtl:getIconConfig()
    return { iconName = "game.activity.TXSurveyActivity.TXSurveyActivityIcon", iconType = 6, order = 2 }
end

function TXSurveyActivityCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({ icon_cfg = self:getIconConfig(), eventType = "create" })
end

function TXSurveyActivityCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({ icon_cfg = self:getIconConfig(), eventType = "destroy" })
end

function TXSurveyActivityCtl:hideIcon()
    UiCompoentControoller.getIconEvent():emit({ icon_cfg = self:getIconConfig(), eventType = "visibility", visible = false })
end


function TXSurveyActivityCtl:getConfigData()  
    if self.configData then
        return self.configData
    end
     self.configData = CCCommonUtilsForLua:getPropDictByIdGroup("activity_panel", self.activityId)
    return  self.configData
end 


function TXSurveyActivityCtl:getActName()
   return self:getConfigData().name 
end

function TXSurveyActivityCtl:getActDesc()
   return self:getConfigData().desc 
end
function TXSurveyActivityCtl:getActReward()
    return self:getConfigData().reward 
end

---是否显示入口图标
function TXSurveyActivityCtl:getIconRedVisible()
    return false
end

function TXSurveyActivityCtl:isOpen()
    return self:check()
end

---打开问卷界面
function TXSurveyActivityCtl:showPopView()
    if not self:check(true) then
        return
    end
    local view = Drequire("game.activity.TXSurveyActivity.TXSurveyActivityView"):create()
    if view then
        PopupViewController:addPopupView(view)
    end
end

---打开问卷（供 View 调用）
---onSuccess：问卷提交成功回调（由 TXSurveyManager 触发）
function TXSurveyActivityCtl:openSurvey(onSuccess)
    local TXSurveyManager = require("game.TXSurvey.TXSurveyManager")
    local SurveyId = self:getConfigData().SurveyId or ""
    TXSurveyManager.openByScene(SurveyId, onSuccess)
end


---数据协议（等后端接口最终确认后调整）
function TXSurveyActivityCtl:reqSurveyData(id)
    local params = {
        {"id",CCString:create(tostring(id))}
    }
    utils.requestServer("surveyActivity.data", params, nil, function(tbl)
        self.isGetReward = tostring(tbl.canReward) == "1"
        gNotifierCenter:trigger("msg_TXSurveyActivity_refresh")
    end)
end
---领奖协议（方法体预留，等后端接口确认后填充）
function TXSurveyActivityCtl:reqSurveyReward(id)
    -- TODO: 替换为实际协议名
    local params = {}
    utils.requestServer("surveyActivity.reward", params, nil, function(tbl)
        -- 服务器确认领奖成功：切换状态并刷新 UI
        self.isGetReward = false
        gNotifierCenter:trigger("msg_TXSurveyActivity_refresh")
    end)
end

---"暂不参与"按钮二次确认弹框
function TXSurveyActivityCtl:showNoGoConfirmDialog()
    local YesNoDialog3 = Drequire('game.CommonPopup.YesNoDialog3')
    local title = getLang("txSurvey_noGo_title") or getLang("52527230") or ""
    local content = getLang("txSurvey_noGo_content") or getLang("52527231") or ""
    local dialog = YesNoDialog3.create(title, content, function()
        self:markNeverShow()
        self:tryDestroyIcon()
        local curView = PopupViewController:call("getCurrentPopupView")
        if curView then
            PopupViewController:call("removePopupView", curView)
        end
    end)
    if dialog then
        PopupViewController:addPopupView(dialog)
    end
end

function TXSurveyActivityCtl:purge()
    self.uiData = nil
    _TXSurveyActivityCtlInstance = nil
end

return TXSurveyActivityCtl
