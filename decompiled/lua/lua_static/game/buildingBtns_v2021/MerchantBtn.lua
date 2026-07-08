--旅行商人
local MerchantBtn = class("MerchantBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function MerchantBtn:create(param)
    local btn = MerchantBtn.new(param)
    btn:initBtn()    
    return btn
end

function MerchantBtn:initBtn()
    local buildType = self.param:valueForKey("buildType"):getCString()
    --阵法拍卖行
    if isFunOpenByKey("formation_train_auction") then
        CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainAuct_face")
        local callback = function()
            -- 6100015=跨服无法使用拍卖行
            self:hideSelf()
            if isCrossServerNow() then
                LuaController:flyHint("", "", getLang("6100015"))
                return
            end
            local view = Drequire('game.formationTrain.auction.FTAuctionView'):create();
            PopupViewController:addPopupInView(view);
            LogController:sendUserBehaviorEvent("building", 2, buildType, "trainAuction")
        end 
        self:addBtn({
            icon = "ftAuct_btnIcon.png",
            text = "9440888",    --9440888=拍卖行
            btnKey = "formationTrainAuction",
            callback = callback
        })
    end
    -- 
    --拍卖行
    if CCCommonUtilsForLua:isFunOpenByKey("auction") then
        local callback = function()
            self:hideSelf()
            open_AuctionHouseView()
			LogController:sendUserBehaviorEvent("building", 2, buildType, "auction")
        end 
        self:addBtn({
            icon = "AuctionHouse.png",
            text = "9440888",    --9440888=拍卖行
            btnKey = "auctionHouse",
            callback = callback
        })
    end
    
    --旅行商人
    local callback = function()
        self:hideSelf()
        
        if CCCommonUtilsForLua:isFunOpenByKey("hotstore_new") then
            open_NewMerchantView()
        else
            local MerchantView = Drequire("game.CommonPopup.Merchant.MerchantView")
            local view = MerchantView:create()
            PopupViewController:addPopupInView(view)
        end
		LogController:sendUserBehaviorEvent("building", 2, buildType, "hotstore")
    end 
    self:addBtn({
        icon = "icon_merchante_rukou.png",
        text = "133178",    --133178=旅行商人
        callback = callback
    })

    -- --装扮商城，全部移到喷泉里
    -- if not AvatarController:getInstance():isFunOpenSkinMall() then--崔家豪，老版本才显示装扮商城
    --     if FunBuildController:call("getMainCityLv") >= 5 then
    --         local callback = function()
    --             self:hideSelf()

    --             local shopV1Ins = require("game.LiBao.AvatarShop.AvatarShopV1Mgr").getInstance()
    --             if shopV1Ins:isOpen() then
    --                 shopV1Ins:showMainView()
    --             else
    --                 local AvatarViewEx = Drequire("game.avatar.AvatarViewEx")
    --                 local view = AvatarViewEx.create()
    --                 PopupViewController:call("addPopupInView", view)
    --             end
    --             LogController:sendUserBehaviorEvent("building", 2, buildType, "avatar")
    --         end
    --         local fileName = CCLoadSprite:call("loadDynamicResourceByName", "AvatarShopV1_face") and "AvatarShopV1_09.png" or "cityskin_status.png"
    --         self:addBtn({
    --             icon = fileName,
    --             text = "9900289",    --9900289=装扮商城
    --             btnKey = "avatarShop",
    --             callback = callback
    --         })
    --     end
    -- end

    --银行
    if CCCommonUtilsForLua:isFunOpenByKey("bank") and FunBuildController:call("getInvestBankState") then
        local callback = function()
            self:hideSelf()
            
            local bank = Drequire("game.activity.bank.ActivityBankView"):create()
            PopupViewController:addPopupInView(bank)
		    LogController:sendUserBehaviorEvent("building", 2, buildType, "bank")
        end 
        self:addBtn({
            icon = "icon_investEntrance.png",
            text = "9400563",    --9400563=投资商会
            callback = callback
        })
    end

    --商城
    if CCCommonUtilsForLua:isFunOpenByKey("mall_integration") then
        local callback = function()
            self:hideSelf()
            
            openAllStoreView()
		    LogController:sendUserBehaviorEvent("building", 2, buildType, "store")
        end 
        self:addBtn({
            icon = "icon_investEntrance.png",
            text = "104900",    --104900=商城
            btnKey = "store",
            callback = callback
        })
    end

    --商旅
    if CCCommonUtilsForLua:isFunOpenByKey("bodyguard") then
        local callback = function()
            self:hideSelf()
            FunBuildController:call("SendRecordeToServer", "commercial_start")
            require("game.commercialDarts.CommercialController").getInstance():showPopView()
            LogController:sendUserBehaviorEvent("building", 2, buildType, "caravanEvent")
        end 
        self:addBtn({
            icon = "icon_camel.png",
            text = "41576000",    --41576000=商旅活动
            btnKey = "commercial_camel",
            needGuide = true,
            callback = callback
        })

        local callback = function()
            self:hideSelf()
            
            local view = Drequire("game.commercialDarts.CommercialStoreView"):create()
            PopupViewController:addPopupInView(view)
            LogController:sendUserBehaviorEvent("building", 2, buildType, "caravanStore")
        end 
        CCLoadSprite:call("doResourceByCommonIndex", 520, true)
        self:addBtn({
            icon = "icon_camel_store.png",
            text = "41576114",    --41576114=商旅商城
            btnKey = "caravanStore",
            callback = callback
        })
    end
end

return MerchantBtn