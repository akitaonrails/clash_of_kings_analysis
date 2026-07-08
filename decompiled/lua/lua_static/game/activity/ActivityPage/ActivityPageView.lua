local ActivityPageView = class("ActivityPageView",
    function()
        return PopupBaseView:create()
    end
)
ActivityPageView.__index = ActivityPageView
local MARK_START_TIME_KEY = 'ActivityPage_StartTime_'
function ActivityPageView:create(tbl,controlType)
    local view = ActivityPageView.new()

    

    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
    CCLoadSprite:call("loadDynamicResourceByName", "manual")
    Drequire("game.activity.ActivityPage.ActivityPageView_ui"):create(view, 5)
    
    
    GlobalDataCtr.setViewCokPaymentNoConsize(true)
    
   
    if view:initView(tbl,controlType) then
        return view
    end
end


function ActivityPageView:initView(tbl,controlType)
    --ipad 适配
    if GlobalDataCtr.checkIsGreenServer() then 
        local size =    self:getContentSize()
        local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66))
    end 
  
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self:setHDPanelFlag(true)
        self.ui.nodeccb:setScale(2)
    end

    controlType = controlType or 1
    self.ui.m_nameLabel:setString(getLang("180085"))        -- 180085=活动
    local list = {}
    if tbl == nil then
        self.m_isKpiList = true
        local pageIds = ActivityController.getInstance():getSortedActivityPageIds(controlType)
        if table.isNilOrEmpty(pageIds) then
            return false
        end
        tbl = pageIds
        for i, id in pairs(tbl) do
            local info = ActivityController:call("getActPageInfo", id)
            if info == nil then
                info = ActivityPageController:getDailyPageInfo(id)
            end
            if info then
                info.weight = info.weight or tonumber(CCCommonUtilsForLua:getPropByIdGroup("activity_page", id, "weight")) or 0
                local saveKey = MARK_START_TIME_KEY .. id
                local startTime = 0
                if id == "9012501" and RepayController.getInstance():isBegin() then--累计充值
                    startTime = RepayController.getInstance().m_startTime
                else
                    local activityId = info:call("getCallActivityId")
                    local getActObj = ActivityController:call("getActObj", activityId)
                    if getActObj then
                        startTime = tonumber(getActObj:getProperty("startTime"))
                    end
                end
                local preStartTime = cc.UserDefault:getInstance():getIntegerForKey(saveKey, 0)
                list[#list + 1] = {
                    pageInfo = info, 
                    parent = self.ui.m_infoList,
                    id = id,
                    controlType = controlType,
                    weight = info.weight,
                    isNew = startTime > preStartTime,
                    endTime = info:call("getEndTime"),
                    startTime = startTime,
                }
            end
        end
    else
        for i, info in pairs(tbl) do
            info.weight = info.weight or tonumber(CCCommonUtilsForLua:getPropByIdGroup("activity_page", id, "weight")) or 0
            list[i] = {
                pageInfo = info,
                id = info.m_id,
                parent = self.ui.m_infoList,
                controlType = controlType,
                weight = info.weight
            }
        end
    end
    -- 根据是否新上线、endtime、weight、id排序
    table.sort(list, function(d1, d2)
        local endTime1 = atoi(d1.endTime)
        local endTime2 = atoi(d2.endTime)
        if d1.isNew ~= d2.isNew then
            return d1.isNew
        elseif d1.weight ~= d2.weight then
            return d1.weight > d2.weight
        elseif endTime1 ~= endTime2 then
            return endTime1 < endTime2
        else
            return tonumber(d1.id) < tonumber(d2.id)
        end
    end)
    self.ui:setTableViewDataSource("m_pTableView1", list)
    self.m_list = list

    dump(self.m_list,"活动id")
    
    local frameTitle = CCLoadSprite:call("getSF", "506_xiaochou.png")

    if not frameTitle then
        frameTitle = CCLoadSprite:call("loadResource", "57084_ad1.png")
        local children = self.ui.m_downBgNode:getParent():getChildren()
        local node;
        for _, c in pairs(children) do 
            if tolua.type(c) == "cc.Sprite" then
                node = c
                break
            end
        end
        local y = node:getPositionY()
        node:setPositionY(y - 50)
        node:setSpriteFrame(frameTitle)
        node:setScaleX(0.9)
        node:setScaleY(0.6)
        self.ui.m_ext_diban:setVisible(true)
    else
        self.ui.m_ext_diban:setVisible(false)
    end
    return true
end

function ActivityPageView:onEnter()
end

function ActivityPageView:onExit()
    Dprint("")
end

function ActivityPageView:update(dt)
end

function ActivityPageView:onTouchBegan(x, y)
    return false
end

function ActivityPageView:onTouchMoved(x, y)

end

function ActivityPageView:onTouchEnded(x, y)
end

function ActivityPageView:onCloseBtnClick()
    PopupViewController:call("removeLastPopupView")
end

function ActivityPageView:onCleanup()
    if self.m_isKpiList then
        for _,data in ipairs(self.m_list) do
            if data.isNew then
                local saveKey = MARK_START_TIME_KEY .. data.id
                cc.UserDefault:getInstance():setIntegerForKey(saveKey, data.startTime)
            end
        end
    end

    GlobalDataCtr.setViewCokPaymentNoConsize(false)
end

return ActivityPageView



