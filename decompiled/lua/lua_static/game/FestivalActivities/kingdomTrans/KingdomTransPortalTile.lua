KingdomTransPortalTile = class("KingdomTransPortalTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

function KingdomTransPortalTile:create( index )
    if CCCommonUtilsForLua:isFunOpenByKey("king_hero") then
        local tile = KingdomTransPortalTile.new(index)
        if tile:initView(index) then
            return tile
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("152622"))
    end
end

function KingdomTransPortalTile:ctor(index)
    self.cityIndex = index
end

function KingdomTransPortalTile:initView( index )
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end

    self.cityInfo = cityInfo
    self.dataBack = false
    registerNodeEventHandler(self)
    self:call("addToParent")
    self:refreshView()

    return true
end

function KingdomTransPortalTile:refreshView()
    if self.cityInfo == nil then
        return
    end
    self:call("setButtonCount", 1)
    self:call("setButtonName", 1, _lang("115331"))
    self:call("setButtonState", 1, TileButtonState.ButtonKingdomTransPortal)
    local function callback() self:clickSoldireInfo() end
    self:call("setButtonCallback", 1, cc.CallFunc:create(callback))
end

function KingdomTransPortalTile:clickSoldireInfo()
    local actID = require("game.FestivalActivities.FestivalActKingdomTransController").getInstance().actID or ""
    local view = Drequire("game.FestivalActivities.kingdomTrans.KingdomTransView"):create(actID)
    PopupViewController:addPopupInView(view)
    self:closeTile()
end

function KingdomTransPortalTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")  
    self:call("closeThis")
end
