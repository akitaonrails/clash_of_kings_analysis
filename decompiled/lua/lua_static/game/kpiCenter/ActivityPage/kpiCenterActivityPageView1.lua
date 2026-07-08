local kpiCenterActivityPageView1 = class("kpiCenterActivityPageView1",
    function()
        return cc.Layer:create()
    end
)
kpiCenterActivityPageView1.__index = kpiCenterActivityPageView1
local kpiCenterActivityPageController = require("game.kpiCenter.ActivityPage.kpiCenterActivityPageController").getInstance()

function kpiCenterActivityPageView1:create(viewSize)
    local view = kpiCenterActivityPageView1.new()
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
    CCLoadSprite:call("loadDynamicResourceByName", "manual")

	local path = "game.kpiCenter.ActivityPage.kpiCenterActivityPageView1_ui"
    Drequire(path):create(view,1,viewSize)
    if view:initView() then
        return view
    end
end

local MARK_START_TIME_KEY = 'kpiCenter_StartTime_'

function kpiCenterActivityPageView1:initView()
    --ipad 适配
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self:setHDPanelFlag(true)
        self.ui.nodeccb:setScale(2)
    end

    local list = kpiCenterActivityPageController:getActivityPageTbl(self.ui.m_infoList)

    -- dump(list)
    
    table.sort(list, function(d1, d2)
        -- dump(d1, "d1")
        -- dump(d2, "d2")

        if d1.isFirst ~= d2.isFirst then
            -- 1true 1false
            return d1.isFirst 
        else
            if not d1.isFirst then
                -- 2false
                if d1.isHot ~= d2.isHot then
                    --  1true 1falsde
                    return d1.isHot
                else
                    if not d1.isHot then
                        -- 2false
                        if d1.isToday ~= d2.isToday then
                            --  1true 1falsde
                            return d1.isToday
                        end
                    end
                end
            end
        end
        
        return (tonumber(d1.id) or 0) < (tonumber(d2.id) or 0)
    end)

    self.ui:setTableViewDataSource("m_pTableView", list)
    self.m_list = list
    
    return true
end

function kpiCenterActivityPageView1:onEnter()
end

function kpiCenterActivityPageView1:onExit()
end

function kpiCenterActivityPageView1:update(dt)
end

function kpiCenterActivityPageView1:onTouchBegan(x, y)
    return false
end

function kpiCenterActivityPageView1:onTouchMoved(x, y)

end

function kpiCenterActivityPageView1:onTouchEnded(x, y)
end

function kpiCenterActivityPageView1:onCleanup()
    for _, data in ipairs(self.m_list) do
        if data.isFirst then
            if data.pageID ~= nil or data.panelID ~= nil then
                local saveKey = MARK_START_TIME_KEY

                if data.pageID ~= nil then
                    saveKey = saveKey .. data.pageID
                elseif data.panelID ~= nil then
                    saveKey = saveKey .. data.panelID
                end

                cc.UserDefault:getInstance():setIntegerForKey(saveKey, data.startTime)
            end
        end
    end
end

return kpiCenterActivityPageView1



