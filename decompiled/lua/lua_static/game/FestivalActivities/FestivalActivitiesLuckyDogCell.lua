--中奖名单
local FestivalActivitiesLuckyDogCell = class("FestivalActivitiesLuckyDogCell", function()
    return cc.TableViewCell:create()
end)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesLuckyDogCell_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
    default_ccb_ui = "game.FestivalActivities.FestivalActivitiesLuckyDogCell_v2_ui"
end
function FestivalActivitiesLuckyDogCell:create(idx)
    local view = FestivalActivitiesLuckyDogCell.new()
    Drequire(default_ccb_ui):create(view, 0)
    return view
end

function FestivalActivitiesLuckyDogCell:refreshCell(info , idx)
    self.m_info = info
    if info.getMore ~= nil then
        self.ui.m_getMoreNode:setVisible(true)
        self.ui.m_infoRootNode:setVisible(false)
        self.ui.m_getMoreLabel:setString(getLang("112120"))--查看更多
        self.parent = info.parent
    else
        self.ui.m_getMoreNode:setVisible(false)
        self.ui.m_infoRootNode:setVisible(true)
        if info.name and info.name ~= "" then
            self.ui.m_pNameLabel:setString(info.name)
        end
        local str = "#" -- 138027=王国
        if info.kingdom and info.kingdom ~= "" then
            str = str .. info.kingdom
        end
        self.ui.m_sNumLabel:setString(str)
        if info.lotteryNum then
            self.lottery_num = info.lotteryNum
            self.ui.m_numLabel:setString(getLang("4249939",self.lottery_num))
        end
    
        self.ui.m_headNode:removeAllChildren()
    
        local pic = info.pic
        if not pic or pic == "0" or pic == "" then
            pic = "g044.png"
        else
            pic = pic .. ".png"
        end
        local picfraId = info.picfraId
        if not picfraId then 
            picfraId = 0
        end
    
        local head = CCLoadSprite:call("createSprite", pic)
        -- local head = CCCommonUtilsForLua:call("makeUserHeadIcon",uid, pic, picfraId, 0, 55)
        head:setScale(0.35)
        self.ui.m_headNode:addChild(head)
    end
    
end

function FestivalActivitiesLuckyDogCell:onClickPicBtn(pSender, event)    
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GeneralsPopupView"), "name")
    dict:setObject(CCString:create(self.m_info.uid), "uid")
    LuaController:call("openPopViewInLua", dict)    
end

--点击查看更多
function FestivalActivitiesLuckyDogCell:onClickGetMore()
    if self.parent then
        self.parent:reqHistoryData()
    end
end

return FestivalActivitiesLuckyDogCell