local CityStyleMgr = class("CityStyleMgr")

local _instance

function CityStyleMgr.getInstance()
    if not _instance then
        _instance = CityStyleMgr.new()
    end

    return _instance
end

function CityStyleMgr:ctor()
    self.ishasSmallGame = false 
end

local scrollbkIos = 
{
    {    },
    {
        "Imperial/scrollbk1_1.pvr.ccz"
    },
    {
        "Imperial/scrollbk2_1.pvr.ccz",
        "Imperial/scrollbk2_2.pvr.ccz"
    },
    {
        "Imperial/scrollbk3_1.pvr.ccz",
        "Imperial/scrollbk3_2.pvr.ccz"
    },
    {
        "Imperial/scrollbk4_1.pvr.ccz",
        "Imperial/scrollbk4_2.pvr.ccz"
    },
}

local scrollbkAndroid = 
{
    {    },
    {
        "Imperial/_alpha_scrollbk1_1.pkm"
    },
    {
        "Imperial/_alpha_scrollbk2_1.pkm",
        "Imperial/_alpha_scrollbk2_2.pkm"
    },
    {
        "Imperial/_alpha_scrollbk3_1.pkm",
        "Imperial/_alpha_scrollbk3_2.pkm"
    },
    {
        "Imperial/_alpha_scrollbk4_1.pkm",
        "Imperial/_alpha_scrollbk4_2.pkm"
    },
}

function CityStyleMgr:getPreloadTexture(style)
    style = style or 1

    local resList = {}
    local imperialRes = {0, 21, 22, 23, 24, 25, 26, 27, 28}
    local pvrformat = style > 1 and "Imperial/Imperial_%d.pvr.ccz" or "Imperial/Imperial_%d.pvr"
    local pkmformat = "Imperial/_alpha_Imperial_%d.pkm"
    local android = isAndroid()
    for _, idx in ipairs(imperialRes) do
        local textureName = string.format(pvrformat, idx)
        if android then 
            textureName = string.format(pkmformat, idx) 
        end
        table.insert(resList, textureName)
    end

    local commonRes = {1, 2, 3, 7}
    local pvrformat = "Common/Common_%d.pvr"
    local pkmformat = "Common/_alpha_Common_%d.pkm"
    
    for _, idx in ipairs(commonRes) do
        local textureName = string.format(pvrformat, idx)
        if android then 
            textureName = string.format(pkmformat, idx) 
        end
        table.insert(resList, textureName)
    end

    local scrollbk
    if android then
        scrollbk = scrollbkAndroid[style]
        table.insert(resList, "Battle/_alpha_Battle_soldier.pkm")
        table.insert(resList, "Imperial/_alpha_Imperial_30.pkm")
        table.insert(resList, "Imperial/_alpha_Imperial_31.pkm")
        table.insert(resList, "Imperial/_alpha_Imperial_32.pkm")
    else
        scrollbk = scrollbkIos[style]
        table.insert(resList, "Battle/Battle_soldier.pvr")
        table.insert(resList, "Imperial/Imperial_30.pvr")
        table.insert(resList, "Imperial/Imperial_31.pvr")
        table.insert(resList, "Imperial/Imperial_32.pvr")
    end

    for _, textureName in ipairs(scrollbk) do
        table.insert(resList, textureName)
    end

    return resList
end

function CityStyleMgr:showStyleView(showType,ishasSmallGame,isViewCity)
    SceneController:call("gotoScene", SCENE_ID_DUMMY)
    self.ishasSmallGame = ishasSmallGame
    self.isViewCity = isViewCity
    local view = Drequire("game.civilization.CityStyle.CityStyleView").new(showType)
    PopupViewController:addPopupInView(view)
end

function CityStyleMgr:changeStyle(style, zoom, time, show_type)
    self.previewZoom = zoom
    self.previewTime = time

    utils.requestServer('innerCitySkin.changeSkin', 
        {
            {"type", CCInteger:create(style)}
        }, nil, 
        function (tbl)
            if show_type == 0 then
                LogController:sendBiEvent("new_user_process_order", {flag = "index_2_end"})
            end
            CCSafeNotificationCenter:postNotification("CityStyleView:removeWait")
            self:parseData(tbl)
        end
        )
end

function CityStyleMgr:parseData(tbl)
    -- dump(tbl, "CityStyleMgr:parseData")

    local style = atoi(tbl.innerCitySkin)
    local playerInfo = GlobalData:call("getPlayerInfo")
    playerInfo:call("setInnerCitySkin", style)

    cc.Director:getInstance():getTextureCache():removeUnusedTextures()
    DynamicUpdateController:call("GetSingle"):call("SetRaceType", atoi(tbl.innerCitySkin) - 1)
    require("game.ImperialScene.ImperialScenePosManager").getInstance():reset()
    FunBuildController:call("clearPath")
    require("game.guide.LuaGuideController").getInstance():setProcessKey()

    self:showProcess(style)

    if  CCCommonUtilsForLua:isFunOpenByKey("minigame_open")  and self.ishasSmallGame then 

        return 
    end 
    
    if CCCommonUtilsForLua:isFunOpenByKey("inner_city_style_loadshow") and  (not (self.isViewCity and self.isViewCity == "1")) then
        cc.UserDefault:getInstance():setBoolForKey("citystyle_preview", true)
        cc.UserDefault:getInstance():setStringForKey("citystyle_preview_zoom", self.previewZoom)
        cc.UserDefault:getInstance():setStringForKey("citystyle_preview_time", self.previewTime)
    end
    
end

function CityStyleMgr:showProcess(style)
    local process = Drequire("game.civilization.CityStyle.CityStyleProcess").new(style)
    PopupViewController:addPopupView(process)
end

return CityStyleMgr