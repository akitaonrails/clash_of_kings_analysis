-- @Author:fenghaibin 
-- @Date: 2020-06-01
-- @Description: 码头按钮

local ShipsideBtn = class("ShipsideBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function ShipsideBtn:create(param)
    local btn = ShipsideBtn.new(param)
    btn:initBtn()    
    return btn
end

function ShipsideBtn:initBtn()
    -- 增加7日签到开关
    if CCCommonUtilsForLua:isFunOpenByKey("sign_7") then
        local openSevenDaySign = function()
            self:hideSelf()
            local dict = CCDictionary:create() 
            dict:setObject(CCString:create("PortActView"), "name")
            LuaController:call("openPopViewInLua", dict)
        end 
        self:addBtn({
            icon = "qiandao_icon.png",
            text = "133187",
            callback = openSevenDaySign
        })
    end

    -- 超值好礼
    local k_verson = CCCommonUtilsForLua:getPropById("99022", "k1")
    local k_server = CCCommonUtilsForLua:getPropById("99022", "k1")
    -- 与c程序保持一直，屏蔽掉老功能
    if false and CCCommonUtilsForLua:call("checkVersion", k_verson) 
        and CCCommonUtilsForLua:call("checkServer", k_server) then
        local openSevenDayPayView = function()
            self:hideSelf()
            if not CCCommonUtilsForLua:isFunOpenByKey("luck_draw") then
                local lua_path = "game.LiBao.SevenDayPayView"
                package.loaded[lua_path] = nil
                local view = require(lua_path):create()
                PopupViewController:addPopupInView(view)
            else
                CActivityPopupUIManager:call("popupSevenDayPayView")
            end
        end 
        self:addBtn({
            icon = "7dayIcon.png",
            text = "9000029",   -- 9000029=超值好礼
            callback = openSevenDayPayView
        })
    end

    -- 超值月度好礼
    local openMonthCardView = function()
        self:hideSelf()
        if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
            CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
        else
            local view = MonthCardView:call("create")
            PopupViewController:addPopupInView(view)
        end
    end 
    self:addBtn({
        icon = "monthcard_icon.png",
        text = "101283",
        btnKey = "monthCard",
        callback = openMonthCardView
    })

    -- 每月签到
    if require('game.WelfareIntegrate.signIn.integrateSignInController'):checkOpen() then
        CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
        local openSignIn = function()
            self:hideSelf()
            CCCommonUtilsForLua.jumpToTarget( 7, "28" )
        end 
        self:addBtn({
            icon = "monthlyqiandao_icon.png",
            text = "9200259",   -- 9200259=每月签到
            btnKey = "monthSign",
            callback = openSignIn
        })
    end

    -- 订阅
    local ctl = require("game.LiBao.NewSubscribe.NewSubscribeMgr").getInstance()
    if ctl:isSubscribeOpen() then
        local openSubscribe = function()
            self:hideSelf()
            ctl:OpenView()
        end 
        local redConut = ctl:getRedDotCount()
        self:addBtn({
            icon = "subscribeIcon.png",
            text = "9400581",   -- 9400581=订阅
            redpoint = redConut>0,
            callback = openSubscribe
        })
    end

    -- 永夜城
    if NightCityController:getInstance():isOpen() then
        self:addBtn({
            icon = "NightCity_icon.png",
            text = "52226936",
            btnKey = "LUA_btn_nightCity",
            callback = function ()
                -- SceneController:call("gotoScene", SCENE_ID_NIGHTCITY)
                NightCityController:getInstance():gotoScene()
            end
        })
    end
     
     if CCCommonUtilsForLua:isFunOpenByKey("new_navigation_open") then 
         local NewNavigationCtl = require('game.NewNavigation.NewNavigationCtl'):getInstance()
        if NewNavigationCtl:isOpen() then
            CCLoadSprite:call("loadDynamicResourceByName", "SeaTrade_face")
            self:addBtn({
                icon = "seaTrade_icon.png",
                text = "52247731",
                callback = function ()
                    self:hideSelf()
                    NewNavigationCtl:showPopView(1)
                end
            })
        end
     
     else 
           
        local SeaTradeCtl = require('game.SeaTrade.SeaTradeCtl'):getInstance()
        if SeaTradeCtl:isOpen() then
            CCLoadSprite:call("loadDynamicResourceByName", "SeaTrade_face")
            self:addBtn({
                icon = "seaTrade_icon.png",
                text = "52247731",
                callback = function ()
                    self:hideSelf()
                    SeaTradeCtl:showPopView()
                end
            })
        end
     end 

    --码头航海贸易
   
    --漫游东大路 （开门）
    -- local EastRoadCtl = require("game.EastRoad.EastRoadCtl"):getInstance()
    -- if EastRoadCtl:isOpen() then
    --     local callBack = function ()
    --         self:hideSelf()
    --         EastRoadCtl:showPopView()
    --     end
    --     self:addBtn({
    --         icon = "EastRoad_icon.png",
    --         text = "52045259",
    --         btnKey = "LUA_btn_EastRoad",
    --         needGuide = true,
    --         callback = callBack
    --     })
    -- end


    -- 冒险岛
    local mapleStoryCtl = require("game.activity.MapleStory.ActivityMapleStoryCtl"):getInstance()
    if mapleStoryCtl:isOpen() then

        local mainCityLevel = FunBuildController:call("getMainCityLv")
        local cfgOpenLv = mapleStoryCtl:getOpenLevel()

        self:addBtn({
            icon = "icon_ms_enter.png",
            text = "52792713",
            iconGray = cfgOpenLv > mainCityLevel,
            callback = function ()
                self:hideSelf()

                local mainCityLevel = FunBuildController:call("getMainCityLv")
                local cfgOpenLv = mapleStoryCtl:getOpenLevel()
                if cfgOpenLv > mainCityLevel then --大本等级限制
                    
                    LuaController:flyHint("","",getLang("683152", tostring(cfgOpenLv)))
                else
                    local view = Drequire("game.activity.MapleStory.ActivityMapleStoryMainView"):create()
                    if view ~= nil then
                        PopupViewController:addPopupInView(view)
                    end
                end
            end
        })
    end

end


return ShipsideBtn