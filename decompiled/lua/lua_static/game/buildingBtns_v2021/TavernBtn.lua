--酒馆按钮
local TavernBtn = class("TavernBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function TavernBtn:create(param)
    local btn = TavernBtn.new(param)
    btn:initBtn()    
    return btn
end

function TavernBtn:initBtn()
    --试炼场
    if isFunOpenByKey("training_enter") and ActivityController:call("getInstance"):getProperty("m_isTrialOpen") == 1 
        and GlobalData:call("shared"):getProperty("serverType") ~= ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
        local callback = function()
            self:hideSelf()
            
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("Training1View"), "name")
            LuaController:call("openPopViewInLua", dict)
        end

        if ActivityController:call("getInstance"):getProperty("v2Open") then
            self:addBtn({
                icon = "training_enter.png",
                text = "52045028",   --52045028=试炼排位赛
                callback = callback
            })
        else
            self:addBtn({
                icon = "training_enter.png",
                text = "137525",   --137525=试炼场
                callback = callback
            })
        end
    end

    --幸运转盘
    if isFunOpenByKey("luckyWheel") and GlobalData:call("shared"):getProperty("serverType") ~= ServerType.SERVER_DRAGON_BATTLE_GLOBAL
        and LotteryController:call("isLotteryOn", 1) and LotteryController:call("getOpenFlag2") == 1
        and GlobalData:call("shared"):getProperty("analyticID") ~= "common" and FunBuildController:call("getMainCityLv") >= 5 then
        local callback = function()
            self:hideSelf()

            if LotteryController:call("isLotteryOn") then
                local lotteryInfo = LotteryController:call("shared"):getProperty("lotteryInfo")
                local lotteryType = lotteryInfo:getProperty("type")
                local name = (lotteryType == 2 and "LotteryAct2View" or "LotteryActView")
                local dict = CCDictionary:create() 
                dict:setObject(CCString:create(name), "name")
                LuaController:call("openPopViewInLua", dict)
            else
                --111153=尊敬的领主，由于当地法律规定，转盘暂时关闭。
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("111153"))
            end
        end
        self:addBtn({
            icon = "icon_roulette_s.png",
            text = "111100",   --111100=幸运轮盘
            btnKey = "luckyWheel",
            callback = callback
        })
    end
     
    if   CCCommonUtilsForLua:isFunOpenByKey("desco_activity") and ActivityConditionSystem:getInstance():checkOpen("BPScore", "57706") then 
         
        CCLoadSprite:call("loadDynamicResourceByName", "OnlineDiscon_face")

        local callback = function()
            self:hideSelf()

            local  OnlineDisconCtl  = require("game.OnlineDiscon.OnlineDisconCtl").getInstance()
            OnlineDisconCtl:openOnlineDisconView()
        end

        self:addBtn({
            icon = "yunbengdi_rukouicon.png",
            text = "52575387",   --111100=幸运轮盘
            btnKey = "decallbacksco_activity",
            callback = callback
        })

    end 
    -- --水晶转盘
    -- if CCCommonUtilsForLua:isFunOpenByKey("dragonglass_charge") then
    --     local icon = "icon_roulette_s.png"
    --     local cf = CCLoadSprite:call("getSF", "icon_roulette_crystal.png")
    --     if cf then icon = "icon_roulette_crystal.png" end
        
    --     local callback = function()
    --         self:hideSelf()

    --         local view = Drequire("game.hero.NewUI.HeroGetRotateView"):create("89698","crystal_type")
    --         PopupViewController:call("addPopupInView", view)
    --     end
    --     self:addBtn({
    --         icon = icon,
    --         text = "169892",   --169892=水晶转盘
    --         btnKey = "crystalRoulette",
    --         callback = callback
    --     })
    -- end

    -- --成长手册
    -- if CCCommonUtilsForLua:isFunOpenByKey("power_info") and
    --     GlobalData:call("shared"):getProperty("serverType") ~= ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
    --     local callback = function()
    --         self:hideSelf()

    --         local view = require("game.manual.ManualMainView"):create()
    --         PopupViewController:addPopupInView(view)
    --     end 
    --     self:addBtn({
    --         icon = "manual_icon.png",
    --         text = "161000",   --161000=成长指引
    --         btnKey = "manual",
    --         callback = callback
    --     })
    -- end

    -- --日常奖励
    -- if GlobalData:call("shared"):getProperty("serverType") ~= ServerType.SERVER_DRAGON_BATTLE_GLOBAL 
    --     and FunBuildController:call("getMainCityLv") > 3 then
        
    --     local callback = function()
    --         self:hideSelf()

    --         if CCCommonUtilsForLua:isFunOpenByKey("new_daily_active_switch") then
    --             local view = Drequire("game.NewDailyActive.NewDailyActiveFrameView"):create()
    --             PopupViewController:addPopupInView(view)
    --         else
    --             local view = Drequire("game.Tavern.DailyActiveView"):create()
    --             PopupViewController:addPopupInView(view)
    --         end
    --     end 
    --     self:addBtn({
    --         icon = "dailyActive_icon.png",
    --         text = "133190",   --133190=日常奖励
    --         btnKey = "dailyRewards",
    --         callback = callback,
    --         afterCreateCall = function (btnNode)
    --             if DailyActiveController:call("getDailyActiveOpenFlag") == 1 and DailyActiveController:call("canGetReward") then
    --                 self:addBtnEffect()
    --             end
    --         end
    --     })
    -- end

    if CCCommonUtilsForLua:isFunOpenByKey("study_plan") then 
        -- 学习答题
        CCLoadSprite:call("loadDynamicResourceByName", "GameKnowledge_face")
        local icon = "GK_study_entrance_icon.png"
        local defaultIcon = "icon_buildExtension.png"
        local _,def = utils.getSafeSprite( "GK_study_entrance_icon.png", "icon_buildExtension.png" )
        icon = def and defaultIcon or icon
        local callback = function()
            self:hideSelf()

            local view = Drequire("game.knowledge.GameKnowledgeEnterView"):create()
            PopupViewController:call("addPopupInView", view)
        end
        self:addBtn({
            icon = icon,
            text = "52034884",
            callback = callback
        })
    end

    -- 风云榜
    if isFunOpenByKey("FengYunBang") then
        CCLoadSprite:call("loadDynamicResourceByName", "FengYunBang_face")
        self:addBtn({
            icon = "fengyunbang_icon.png",
            text = "52228093",   -- 52228093=风云榜
            btnKey = "FengYunBang",
            callback = function ()
                local view = Drequire("game.FengYunBang.FengYunBangView"):create()
                if view then
                    PopupViewController:addPopupInView(view)
                end
            end
        })
    end
    --试炼活动
    if ActivityController.getInstance():isOpenBPPage() then
        CCLoadSprite:call("loadDynamicResourceByName", "BPList_face")
        self:addBtn({
            icon = "bplist_icon.png",
            text = "381424",   -- 105383=活动
            btnKey = "BPActivity",
            callback = function ()
                local view = Drequire("game.activity.BP2021.BPListView"):create()
                PopupViewController:addPopupInView(view)
            end
        })
    end

    --好友
    if isFunOpenByKey("race_Prestige_add_building") and not isFunOpenByKey("MGPB_friends_button_628") then --敏感时期屏蔽,好友按钮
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

    --黎明酒馆
    local ctrl = require("game.FestivalActivities.FestivalActDawnTavernCtr").getInstance()
    if ctrl:isOpen() then
        CCLoadSprite:call("loadDynamicResourceByName", "FestivalDawnTavern_face")
        local callback = function()
            self:hideSelf()
        
            local view = Drequire("game.FestivalActivities.dawnTavern.DawnTavernView"):create(ctrl:getActivityId())
            PopupViewController:addPopupView(view)
        end
        self:addBtn({
            icon = "limingjiuguan_icon.png",
            text = "671451",   --671451=黎明酒馆
            callback = callback
        })
    end
    
    if isFunOpenByKey("parkour_game_main") then --小游戏入口
        local PaoKuController = require("game.paoku.PaoKuController").getInstance()
        PaoKuController:loadPaoKuResByName("PaoKuGame_face")
        local callback = function()
            PaoKuController:playGame("ParkourGame_3")

            -- local view = Drequire('game.paoku.mainLevel.PaoKuMainLevelView'):create()
            -- PopupViewController:addPopupInView(view)
            self:hideSelf()
        end
        self:addBtn({
            icon = "limingjiuguan_icon_xiaoyouxi.png",
            text = "52803093",   --关卡
            bindName = "parkour_game_main_Atk_Btn",
            callback = callback
        })
    end
    
end

function TavernBtn:addBtnEffect()
    local btnNode = self:getNodeByKey("dailyRewards")
    if btnNode then
        local particleNode = cc.Node:create()
        btnNode:addChild(particleNode)

        local tmpStart = "QueueGlow_"
        for index = 1, 2 do
            local particle = ParticleController:call("createParticle", string.format("%s%d", tmpStart, index))
            particle:setPositionType(1)
            particleNode:addChild(particle)
        end
    end
end

return TavernBtn