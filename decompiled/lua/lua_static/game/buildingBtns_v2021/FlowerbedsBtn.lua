--[[ 
    喷泉/鼎按钮
 ]]
local FlowerbedsBtn = class("FlowerbedsBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function FlowerbedsBtn:create(param)
    local btn = FlowerbedsBtn.new(param)
    btn:initBtn()    
    return btn
end

function FlowerbedsBtn:initBtn()
    -- 鲜花排行榜
    if CCCommonUtilsForLua:isFunOpenByKey("send_flower") then
        self:addBtn({
            icon = "flower_enter.png",
            btnKey = "flowerRank",
            text = "164310",     --164310=鲜花排行榜
            callback = function()
                self:hideSelf()
                local view = myRequire("game.player.PlayerFlowerView"):create()
                PopupViewController:call("addPopupInView", view)
                
            end
        })
    end

    local isStar = CCCommonUtilsForLua:isFunOpenByKey("k_star_switch")--全服名人录
    -- 君王盛宴
    if ArmyController:call('getInstance'):call("isNewArmsFunOn", "p6_introduce") then
        self:addBtn({
            icon = "glory6Improve.png",
            text = "149900",    --149900=君王盛宴
            callback = function()
                self:hideSelf()
                local view = Drequire("game.Glory6.Glory6Introduction.Glory6IntroductionView"):create()
                PopupViewController:addPopupView(view)
                
            end
        })
    end

    if isStar then
        self:addBtn({
            icon = "SeverRankings_icon.png",
            btnKey = "whoIsWho",
            text = "4511017",    --4511017=名人录
            callback = function()
                self:hideSelf()
                local view = Drequire("game.rank.NewAllRankListView"):create()
                PopupViewController:addPopupInView(view)
            end
        })
    else
        if CCCommonUtilsForLua:isFunOpenByKey("civilization") then
            self:addBtn({
                icon = "civilizatoinIntroduction.png",
                text = "5530100",    --5530100=文明崛起
                callback = function()
                    self:hideSelf()
                    local view = Drequire("game.civilization.prestige.CivilizationIntroductionView").create()
                    PopupViewController:addPopupView(view)                
                end
            })
        end        
    end

    --列王资讯
    local ancCtrl = require("game.association.AssociationNewController").getInstance()
    if CCCommonUtilsForLua:isFunOpenByKey("mail_binding") 
    and ancCtrl:isEntranceOpen() then
        local isBind = ancCtrl:getBindStatus()
        self:addBtn({
            icon = "icon_kingSubscribeNews.png",
            text = "9201334",    --9201334=列王资讯
            redpoint = not isBind,
            callback = function()
                self:hideSelf()
                local view = Drequire("game.association.AssociationNewView"):create()
                PopupViewController:addPopupInView(view)
            end
        })
    end



    -- 公告中心
    if CCCommonUtilsForLua:isFunOpenByKey("MessageCenterOpen") then
        self:addBtn({
            icon = "message_center_icon.png",
            text = "52034802",    --52034802=公告中心
            callback = function()
                self:hideSelf()
                local view = Drequire("game.MessageCenter.MessageCenterView"):create()
                PopupViewController:addPopupView(view) 
            end
        })
    end
    
    

  if CCCommonUtilsForLua:isFunOpenByKey("UpdateAnnouncement") then     
        local sUpdateCtrl = require("game.ServerUpdate.ServerUpdateController").getInstance()
        local  isView  =  sUpdateCtrl:getUpdateDataRealTime();

        if   isView then 
            loadCommonResource(2, true)
            self:addBtn({
                icon = "item012.png",
                text = "102996",    --52034802=更新公告
                callback = function()
                    self:hideSelf()
                    sUpdateCtrl:showUpdateTimeView()
                end
            })
        end
       
   end

   
    --崔家豪，装扮商城移动喷泉处
    -- if AvatarController:getInstance():isFunOpenSkinMall() then
        if FunBuildController:call("getMainCityLv") >= 5 then
            local callback = function()
                self:hideSelf()

                local shopV1Ins = require("game.LiBao.AvatarShop.AvatarShopV1Mgr").getInstance()
                if shopV1Ins:isOpen() then
                    shopV1Ins:showMainView()
                else
                    local AvatarViewEx = Drequire("game.avatar.AvatarViewEx")
                    local view = AvatarViewEx.create()
                    PopupViewController:call("addPopupInView", view)
                end
                LogController:sendUserBehaviorEvent("building", 2, buildType, "avatar")
            end
            local fileName = CCLoadSprite:call("loadDynamicResourceByName", "AvatarShopV1_face") and "AvatarShopV1_09.png" or "cityskin_status.png"
            self:addBtn({
                icon = fileName,
                text = "101482",    --101482=装扮商城
                btnKey = "avatarShop",
                callback = callback
            })
        end
    -- end

    -- 里程碑
    local needLv = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config", "GreenMileStone", "k1")) or 0
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if isFunOpenByKey("milestone_open") and isCrossServerNow() == false and mainCityLv >= needLv then
        CCLoadSprite:call("loadDynamicResourceByName", "GreenMileStone_face")
        self:addBtn({
            icon = "icon_rukou_lichengbei.png",
            text = "53152830", -- 53152830=里程碑
            btnKey = "lichengbei",
            redpoint = require("game.GreenMileStone.GreenMileStoneController").getInstance():checkShowIconRed(),
            callback = function()
                self:hideSelf()
                local view = Drequire("game.GreenMileStone.GreenMileStoneView"):create()
                PopupViewController:addPopupInView(view)  
            end,
        })
    end

    -- Dprint("mvvm框架测试")

end

return FlowerbedsBtn