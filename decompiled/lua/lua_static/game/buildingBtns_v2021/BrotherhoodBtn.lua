--兄弟会按钮
local BrotherhoodBtn = class("BrotherhoodBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function BrotherhoodBtn:create(param)
    local btn = BrotherhoodBtn.new(param)
    btn:initBtn()    
    return btn
end

function BrotherhoodBtn:initBtn()   
    if not CCCommonUtilsForLua:isFunOpenByKey("MGPB_friends_button_628") then --敏感时期屏蔽,好友按钮
        --好友列表
        local callback = function()
            self:hideSelf()
        
            local view = Drequire("game.brotherhood.FriendsView"):create()
            PopupViewController:addPopupInView(view)
        end
        self:addBtn({
            icon = "Friend_list_icon_new.png",
            text = "132103",   --132103=好友
            callback = callback
        })
    end

    --宝藏
    if not GlobalData:call("isChinaPlatForm") then
        local callback = function()
            self:hideSelf()
        
            require "game.brotherhood.TreasureView"
            local view = TreasureView:create()
            PopupViewController:addPopupInView(view)
        end
        self:addBtn({
            icon = "icon_binding_FB.png",
            btnKey = "treasure",
            text = "107050",   --107050=宝藏
            callback = callback
        })
    end

    --附近的人
    if CCCommonUtilsForLua:isFunOpenByKey("players_nearby") then
        local callback = function()
            self:hideSelf()
            MailController:call("showNearByListPopupView")
        end
        self:addBtn({
            icon = "near_by_user_icon.png",
            btnKey = "peopleNearby",
            text = "132439",   --132439=附近的人
            callback = callback
        })
    end

    --召回
    if NewRecallController:getFunOpen() and NewRecallController:checkTimeRight() then
        local callback = function()
            self:hideSelf()
        
            NewRecallController:fireCommonEvent("createNewRecallView")
        end
        self:addBtn({
            icon = "new_recall_icon.png",
            btnKey = "recall",
            text = "145024",   --145024=召回
            callback = callback
        })
    end
    
    --战友招募
    
    local _open, _festId, _actId = require("game.FestivalActivities.FestivalActivitiesController").getInstance():isRecruitActivityOpen()
    local FestivalActRecruitmentCtl = require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance()
    local isNewOpen=  FestivalActRecruitmentCtl:isOpen()
    if isNewOpen or _open then
        local callback = function()
            self:hideSelf()
            if  isNewOpen then
                FestivalActRecruitmentCtl:showPopView()
            elseif _open then
                require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(_festId, _actId)
            end
        end
        CCLoadSprite:call("doResourceByCommonIndex", 209, true)
        self:addBtn({
            icon = "common1_superRally.png",
            btnKey = "comrade",
            text = "4249862",   --4249862=战友招募
            callback = callback
        })
    end

    --联盟召回
    local open, festId, actId = require("game.FestivalActivities.FestivalActivitiesController").getInstance():isAllianceRecallActivityOpen()
    if open then
        local callback = function()
            self:hideSelf()
        
            require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(festId, actId)
        end
        CCLoadSprite:call("doResourceByCommonIndex", 209, true)
        self:addBtn({
            icon = "guozhan_allyGift.png",
            btnKey = "conveningAllies",
            text = "4250154",   --4250154=盟友召集
            callback = callback
        })
    end
end

return BrotherhoodBtn
