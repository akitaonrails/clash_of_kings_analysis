KingdomTransBarracksTile = class("KingdomTransBarracksTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

function KingdomTransBarracksTile:create( index )
    if CCCommonUtilsForLua:isFunOpenByKey("king_hero") then
        local tile = KingdomTransBarracksTile.new(index)
        if tile:initView(index) then
            return tile
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("152622")) 
    end
end

function KingdomTransBarracksTile:ctor(index)
    self.cityIndex = index
end

function KingdomTransBarracksTile:initView( index )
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

function KingdomTransBarracksTile:refreshView()
    if self.cityInfo == nil then
        return
    end
    self:call("setButtonCount", 2)
    self:call("setButtonName", 2, _lang("650219"))
    self:call("setButtonState", 2, TileButtonState.ButtonKingdomTransBarrack)
    local function callback() self:clickSoldireInfo() end
    self:call("setButtonCallback", 2, cc.CallFunc:create(callback))

    self:call("setButtonName", 3, _lang("650199"))
    self:call("setButtonState", 3, TileButtonState.ButtonKingdomTransBattle)
    local function callback() self:clickBattle() end
    self:call("setButtonCallback", 3, cc.CallFunc:create(callback))
end

function KingdomTransBarracksTile:clickSoldireInfo()
    self:closeTile()
    local view = Drequire("game.FestivalActivities.kingdomTrans.KingdomTransHerosView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

function KingdomTransBarracksTile:clickBattle()
    self:closeTile()
    --KingdomTransWarPrepareView
    local view = Drequire("game.FestivalActivities.kingdomTrans.KingdomTransWarPrepareView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

function KingdomTransBarracksTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
