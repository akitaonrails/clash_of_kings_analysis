--[[ 
    喷泉/鼎按钮
 ]]
local FlowerbedsBtn = class("FlowerbedsBtn", Drequire("game.buildingBtns.SpeBuildingBtn"))

function FlowerbedsBtn:create(param)
    local btn = FlowerbedsBtn.new(param)
    btn:initBtn()    
    return btn
end

function FlowerbedsBtn:initBtn()
    -- 鲜花排行榜
    if CCCommonUtilsForLua:isFunOpenByKey("send_flower") then
        self:addBtn("flower_enter.png", "164310", --164310=鲜花排行榜
            function()
                self:hideSelf()
                local view = myRequire("game.player.PlayerFlowerView"):create()
                PopupViewController:call("addPopupInView", view)
                
            end
        )
    end

    local isStar = CCCommonUtilsForLua:isFunOpenByKey("k_star_switch")--全服名人录

    -- 君王盛宴
    if ArmyController:call('getInstance'):call("isNewArmsFunOn", "p6_introduce") then
        self:addBtn("glory6Improve.png", "149900", --149900=君王盛宴
            function()
                self:hideSelf()
                local view = Drequire(game.Glory6.Glory6Introduction.Glory6IntroductionView):create()
                PopupViewController:addPopupView(view)
                
            end
        )
    end

    if isStar then
        if FunOpenController:isShow("fun_whoswho") then
            self:addBtn("SeverRankings_icon.png", "4511017", --4511017=名人录
                function()
                    self:hideSelf()
                    local view = Drequire("game.rank.NewAllRankListView"):create()
                    PopupViewController:addPopupInView(view)
                end
            )
        end
    else
        if CCCommonUtilsForLua:isFunOpenByKey("civilization") then
            self:addBtn("civilizatoinIntroduction.png", "5530100", --5530100=文明崛起
                function()
                    self:hideSelf()
                    local view = Drequire("game.civilization.prestige.CivilizationIntroductionView").create()
                    PopupViewController:addPopupView(view)                
                end
            )
        end        
    end

    --列王资讯
    local ancCtrl = require("game.association.AssociationNewController").getInstance()
    if CCCommonUtilsForLua:isFunOpenByKey("mail_binding") 
    and ancCtrl:isEntranceOpen() then
        local isBind = ancCtrl:getBindStatus()
        self:addBtn("icon_kingSubscribeNews.png", "9201334", --9201334=列王资讯
            function()
                self:hideSelf()
                local view = Drequire("game.association.AssociationNewView"):create()
                PopupViewController:addPopupInView(view)
            end, not isBind
        )
    end

    -- 公告中心
    if CCCommonUtilsForLua:isFunOpenByKey("MessageCenterOpen") then
        self:addBtn("message_center_icon.png", "52034802", --52034802=公告中心
            function()
                self:hideSelf()
                local view = Drequire("game.MessageCenter.MessageCenterView"):create()
                PopupViewController:addPopupView(view) 
            end)
    end
    --亚马逊 
    if CCCommonUtilsForLua:isFunOpenByKey("amazon_activity_support") and PlayerInfoController:getRegCountry() ~= "CN" and PlayerInfoController:getRegCountry() ~= "RU" 
        and LocalController:call("getLanguageFileName") ~= "ru" then
        CCLoadSprite:call("doResourceByCommonIndex", 209, true)
        self:addBtn("amazon_activity_icon_1.png", "",
            function()
                self:hideSelf()
                -- 新增打点
                LogController:postEventLog("AmazonBuildingIconClick")

                local view = Drequire("game.activity.web.WebActivityView"):create(nil, "AmazonActivity")
                PopupViewController:addPopupInView(view)
            end,
            nil, 65
        )
    end
    --更新公告按钮(怀旧服)
    if GlobalDataCtr.checkIsGreenServer()	and CCCommonUtilsForLua:isFunOpenByKey("UpdateAnnouncement") then     
        local sUpdateCtrl = require("game.ServerUpdate.ServerUpdateController").getInstance()
        local  isView  =  sUpdateCtrl:getUpdateDataRealTime();
        loadCommonResource(2, true)
        self:addBtn("item012.png", "102996", --102996=更新公告
        function()
            self:hideSelf()
            if   isView then 
                sUpdateCtrl:showUpdateTimeView()
            end
        end)
    end

    --适配按钮位置
    self:adapt()
end

return FlowerbedsBtn
