SBFWallTile = class("SBFWallTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

function SBFWallTile:create( index )
    local tile = SBFWallTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function SBFWallTile:ctor(index)
    self.cityIndex = index
end

function SBFWallTile:initView( index )
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end

    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")
    -- dump(self.luaMap)

    self.dataBack = false
    registerNodeEventHandler(self)
    self:call("addToParent")
    self:refreshView()
    self:createShareBtn()
    return true
end

function SBFWallTile:createShareBtn()
    local point = WorldController:call("getPointByIndex", tonumber(self.cityIndex))
    local menuItem = SBFEController.getInstance():getShareButton(point,0)
    self:call("addNewNodeToRootNode", menuItem)
end

function SBFWallTile:onEnter()

end

function SBFWallTile:onExit()
   
end

function SBFWallTile:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    self:call("setButtonCount", 2)
     if CCCommonUtilsForLua:isFunOpenByKey("activity_visit_city") then
        self:call("setButtonCount", 3)
        setCallBack(getLang("681684"), 1, self.clickVisite, TileButtonState.ButtonBarracks_Reward)
    end
    setCallBack(getLang("41576003"), 3, self.information, TileButtonState.ButtonCommercial) -- 108730=说明
    setCallBack(getLang("41576038"), 2, self.scout, TileButtonState.ButtonScout) -- 108539=侦查   

   
end

function SBFWallTile:information()
    if CCCommonUtilsForLua:isFunOpenByKey("bodyguard") then
        -- require("game.commercialDarts.CommercialController").getInstance():showPopView()
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
    self:closeTile()
end

function SBFWallTile:scout()
    if CCCommonUtilsForLua:isFunOpenByKey("bodyguard") then
        if not GlobalData:call("getPlayerInfo"):call("isInAlliance") then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))
            self:closeTile()
            return
        end

        local index = atoi(self.luaMap.index)
        SBFEController.getInstance():scout(index, nil, getLang(StationName[index]))
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
    self:closeTile()
end
function SBFWallTile:clickVisite()
     require('game.FestivalActivities.FestivalActVisiteSiteCtr').getInstance():popMapVisiteSitePopView(self.cityIndex)
end



function SBFWallTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    
    self:call("closeThis")
end
