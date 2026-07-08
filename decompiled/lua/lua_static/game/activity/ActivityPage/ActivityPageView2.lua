
-- /Users/mac/Documents/my_projects/cok/client/IF/Resources/lua_static/game/activity/ActivityPage/ActivityPageView2.lua
local superClass = require("game.activity.ActivityPage.ActivityPageView")
local ActivityPageView2 = class("ActivityPageView2",superClass)
-- functionOn pay_user_reward
function ActivityPageView2:create(tbl,controlType)
    local view = ActivityPageView2.new()
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
    Drequire("game.activity.ActivityPage.ActivityPageView_ui"):create(view, 0)
    if view:initView(tbl,controlType) then
        view:initView2(tbl)
        return view
    end
end

function ActivityPageView2:initView2(tbl)
    self.ui.m_nameLabel:setString(getLang("350351"))
    
    ---针对伊朗地区,累消标题图替换 
    if checkIsFromCountry("IR",false) then
        CCLoadSprite:doResourceByCommonIndex(8,true)
        local sf = CCLoadSprite:call("getSF", "PG_upPic.png")
        self.ui.m_titleSprite:setSpriteFrame(sf)
        self.ui.m_titleSprite:setPositionY(420)
    end
end

return ActivityPageView2



