--医疗帐篷功能按钮(不包含升级与详情按钮)
local MainCityBtn = class("MainCityFunBtn", Drequire("game.buildingBtns.BuildingAddBtn"))

function MainCityBtn:create(param)
    local btn = MainCityBtn.new(param)
    btn:initBtn()    
    return btn
end

function MainCityBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()
    local cityLv = FunBuildController:call("getMainCityLv")
    -- 皮肤缩放功能入口
    -- local avatarLv = FunOpenController:getLimitLv(FUN_ICON_UI_AVATAR)
    -- local skinScaleMgrIns = require('game.skinScale.SkinScaleMgr').getInstance()
    -- if cityLv >= avatarLv and skinScaleMgrIns:isOpen() then
    --     self:addCustomBtn(function (  )
    --         return skinScaleMgrIns:isOpen()
    --     end,nil,'icon_SkinScaleBtn.png','cityskin_status.png','132206','skinScaleEntry',function (  )--132206=自定义
    --         skinScaleMgrIns:OpenView()
    --     end)
    -- end

    -- 城市增益入口
    local buffLv = FunOpenController:getLimitLv(FUN_ICON_UI_CITYBUFF)
    if FunOpenController:isShowAndDef("fun_cityBuff", cityLv >= buffLv) then
        local callback = function()
            self:hideSelf()
            -- local view = Drequire("game.CommonPopup.ItemStatusView"):create()
            -- PopupViewController:addPopupInView(view)
            onFireEvent("open_ItemStatusView")
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local level = playerInfo:getProperty("level")
            FBUtiliesInLua:call("appEventCityEffectLog", cityLv, level)
            LogController:sendUserBehaviorEvent("building", 2, tostring(FUN_BUILD_MAIN), "buff")
        end
        self:addBtn({
            icon = "tile_pop_icon20.png",
            text = "102282",    --102282=城市增益
            callback = callback,
            btnKey = "cityBuff",
        })
    end

    self:addExtensionBtn()

    --城建排行榜入口
    if FunOpenController:isShowAndDef("fun_cityConstruction", cityLv > 14) and CCCommonUtilsForLua:isFunOpenByKey("building_rank")  then
        CCLoadSprite:call("loadDynamicResourceByName", "buildExtension_face")
        local callback = function()
            self:hideSelf()
            local view = Drequire("game.buildExtension.buildRankAct.BuildRankMainView"):create()
            if view then
                PopupViewController:addPopupInView(view)
            end        
        end
        local iconName = "icon_buildExtension.png"
        local sf = CCLoadSprite:call("getSF", "icon-xinchengbao.png")
        if sf then
            iconName = "icon-xinchengbao.png"
        end
        self:addBtn({
            icon = iconName,
            text = "195001",    --195001=城建之神
            callback = callback,
            btnKey = "buildRank",
            })
    end

    -- 新皮肤商城入口
    if CCCommonUtilsForLua:isFunOpenByKey("avatar_shop_level_limit") and FunBuildController:call("getMainCityLv") >= 5 then
        local avatarV1Ins = require('game.LiBao.AvatarShop.AvatarShopV1Mgr').getInstance()
        self:addCustomBtn(function (  )
            return avatarV1Ins:isOpen()
        end,avatarV1Ins:getDynRes(),'AvatarShopV1_09.png','icon_buildExtension.png','9900289','avatarV1Entry',function (  )
            avatarV1Ins:showMainView()
        end)
    end

    -- 纪元按钮
    if CCCommonUtilsForLua:isFunOpenByKey("era_stage_setting") then
        CCLoadSprite:call("doResourceByCommonIndex", 209, true)
        self:addBtn({
            icon = "epoch_icon.png",
            text = "52145660", -- 52145660=王国编年史
            callback = function()
                self:hideSelf()
                local view = Drequire("game.Epoch.EpochInfoView"):create()
                PopupViewController:addPopupInView(view)
            end,
            btnKey = "epochView",
        })
    end
end

return MainCityBtn
