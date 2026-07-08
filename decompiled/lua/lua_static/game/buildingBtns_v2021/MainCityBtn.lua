--医疗帐篷功能按钮(不包含升级与详情按钮)
local MainCityBtn = class("MainCityFunBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function MainCityBtn:create(param)
    local btn = MainCityBtn.new(param)
    btn:initBtn()    
    return btn
end

function MainCityBtn:initBtn()
    self.buildType = self.param:valueForKey("buildType"):intValue()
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

    -- 详情
    self:addDetailBtn()

    --如果开启了新手村，则显示一个升级按钮，点击之后提示，新手村不能升级
    if BeginnerStoryMgr:isInBeginnerStory() then 
        local callback = function()
            LuaController:flyHint("", "", getLang("52667532"))
        end
        self:addBtn({
            icon = "build_up_icon.png",
            text = "102270",    --102282=城市增益
            callback = callback,
            btnKey = "up",
        })
    else
        -- 升级/加速
        self:addUpgradeOrSpeedBtn()
    end

    -- 装扮
    self:addAvatarBtn()

    -- 城市增益入口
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

    self:addExtensionBtn()

    --城建排行榜入口
    if cityLv > 14 and CCCommonUtilsForLua:isFunOpenByKey("building_rank")  then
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

    -- 异界传奇
    if CCCommonUtilsForLua:isFunOpenByKey("outland_legend") then 
        if isCrossServerNow() then 
		--	LuaController:flyHint("","",getLang("137705"))
			return
		end 
        local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
        local OL_RedDotMgr = require('game.OutlandLegend.OutlandLegendRedDotMgr').getInstance()

        local timeState,timeInfo = OL_Controller:checkEndTime()
        
	    OL_RedDotMgr:checkActHasRedDots()
        local _redpoint = false--OL_RedDotMgr:checkHasDots()
        
        local openLevel  =  OL_Controller:getOutlandLegendModle():getOutlandLegendMainConfig().open_main_city_level 
        local mainCityLv = FunBuildController:call("getMainCityLv")
        if tonumber(mainCityLv) >= tonumber(openLevel) then 

            if timeState ~= -1 then 
                
                if timeState ~= 0 then 
                       self:addBtn({

                    icon = "icon_oLegend.png",
                    text = "52902681", -- 52145660=王国编年史
                    redpoint = _redpoint,
                    endTime = timeInfo.endTime,
                    guidEffect = "dy_Oldking_OldKing_Close_open",
                    dialogId = timeInfo.dialogId,
                    callback = function()

                        local dataPoolMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr
                        local step = dataPoolMgr:getData("dy_Oldking_OldKing_Close_open") or 0
                        
                        if not (step == 1) then 
                            LuaScriptGuideController:getInstance():push("54073561") --情报引导
                            return 
                        end 

                         
                        self:hideSelf()
                        local view = Drequire("game.OutlandLegend.OutlandLegendMainView"):create()
                        PopupViewController:addPopupView(view)
                    end,
                    btnKey = "OutlandLegend",
                })

                end 

              
                
            else 
                    self:addBtn({

                    icon = "icon_oLegend.png",
                    text = "52902681", -- 52145660=王国编年史
                    redpoint = _redpoint,
                    
                    callback = function()
                        self:hideSelf()
                        local view = Drequire("game.OutlandLegend.OutlandLegendMainView"):create()
                        PopupViewController:addPopupView(view)
                    end,
                    btnKey = "OutlandLegend",
                })
            end 
            
        end 
       
    end 

     if cityLv > 15 and AbyssWarController:getInstance():checkOpen() then
        CCLoadSprite:call("loadDynamicResourceByName", "AbyssWar_face")
        CCLoadSprite:call("loadDynamicResourceByName", "General_100")
        CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon_middle")
        self:addBtn({
            icon = "icon_Abysswar.png",
            text = "52793087", -- 169104=深渊战
            guidEffect = "dy_Guide_Abysswar_1_open" ,
            callback = function()
               self:hideSelf()
               LogController:postEventLog("ABYSS_WAR_ENTRANCE",{uid = PlayerInfoController:getUid(), time=getTimeStamp()})
               AbyssWarController.getInstance():createMainView()
            end,
        })

         LuaScriptGuideController:getInstance():push("54073582") --情
    end
end

-- 装扮按钮
function MainCityBtn:addAvatarBtn()
    self:addBtn({
        icon = "cityskin_status.png",
        text = "101482",    --101482=装扮
        btnKey = "avatar",
        callback = function()
            self:hideSelf()
            
            if isFunOpenByKey("avatar") then
                local view = Drequire("game.avatar.AvatarViewEx").create()
                PopupViewController:call("addPopupInView", view)
            else 
                -- PopupViewController::getInstance()->addPopupInView(SkinListView::create());
            end
            LogController:sendUserBehaviorEvent("building", 2, CC_ITOA(self.buildType), "avatar")
        end
    })



end

return MainCityBtn
