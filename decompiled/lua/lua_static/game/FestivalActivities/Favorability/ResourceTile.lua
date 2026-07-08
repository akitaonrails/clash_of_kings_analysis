ResourceTile = class("ResourceTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

function ResourceTile:create( index )
    local tile = ResourceTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function ResourceTile:ctor(index)
    self.cityIndex = index
end

function ResourceTile:initView( index )
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end

    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")
    dump(self.luaMap)

    self.dataBack = false
    registerNodeEventHandler(self)
    self:call("addToParent")

    self:refreshView()

    return true
end


function ResourceTile:onEnter()

end

function ResourceTile:onExit()
   
end

function ResourceTile:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    self:call("setButtonCount", 2)
    setCallBack(getLang("600071"), 2, self.information, TileButtonState.ButtonInformation) -- 108730=说明
    setCallBack(getLang("108731"), 3, self.occupy, TileButtonState.ButtonExplore) -- 108731=探险
end

function ResourceTile:information()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("650183"))
	PopupViewController:addPopupView(view)
    
    self:closeTile()
end

function ResourceTile:occupy()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local myUid = playerInfo:getProperty("uid")
    if self.luaMap.htuid == myUid then
        WorldController:call("openMarchDeploy", self.cityIndex, 0, 0, MarchMethodType.HeroThemeCollect)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("650182", self.luaMap.htname))
    end
    self:closeTile()
end

function ResourceTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
