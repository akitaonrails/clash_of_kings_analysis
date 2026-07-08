
--点击桥弹出
local superClass = Drequire("game.PVE2023.PVEMapTileBaseBtns")
local PVEMapBridgeTileBtns = class('PVEMapBridgeTileBtns', superClass)
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
function PVEMapBridgeTileBtns:create( index )
    local tile = PVEMapBridgeTileBtns.new(index)
    if tile:initView(index) then
        return tile
    end
end
function PVEMapBridgeTileBtns:initView( index )
   
    self.index = index

    return true
end

function PVEMapBridgeTileBtns:addFunBtn()
    local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
	local instance =  PVEMapController:call("getInstance")

    local cityInfo = instance:call("getCityInfoByIndex",  self.index)
    local luaMap = cityInfo:call("getLuaMap")
    local buildState = luaMap.buildState
    local cityType = cityInfo:getProperty('cityType')
    self.isBridge = cityType == WorldCityType.PVE2023_BRIDGE
                   or cityType == WorldCityType.PVE2023_BRIDGE_2
                   or cityType == WorldCityType.PVE2023_BRIDGE_3
                   or cityType == WorldCityType.PVE2023_BRIDGE_4
    self.isMonsterBase = cityType == WorldCityType.PVE2023_MONSTER_BASE_1
                   or cityType == WorldCityType.PVE2023_MONSTER_BASE_2
                   or cityType == WorldCityType.PVE2023_MONSTER_BASE_3
                   or cityType == WorldCityType.PVE2023_MONSTER_BASE_4

   
    if buildState == PVEMapConst.BUILD_STATE.DONATE then
        self:addBtn({
            icon = "PVE_icon_xiujian.png",
            text = "52045267",
            callback = function ()
                self:donate()
                self:onHide()
            end
        })
        return
    end
    if buildState == PVEMapConst.BUILD_STATE.IDLE then
        local cityType = cityInfo:getProperty("cityType")
        if cityType == WorldCityType.PVE_RECRUIT then
            --募兵所
            self:addBtn({
                icon = "PVE_icon_zhaomu.png",
                text = "149016",
                callback = function ()
                    self:recruitment()
                    self:onHide()
                end
            })
            self:addBtn({
                icon = "PVE_icon_jilu.png",
                text = "52630541",
                callback = function ()
                    self:record()
                    self:onHide()
                end
            })
        end
    end
    if buildState == PVEMapConst.BUILD_STATE.IDLE and (self.isBridge or self.isMonsterBase)then
        self:addBtn({
            icon = "PVE_icon_chakan.png",
            text = "105384",
            callback = function ()
                self:info()
                self:onHide()
            end
        })
        return
    end

end
--修建
function PVEMapBridgeTileBtns:donate()
    --弹出捐献面板
    local view = Drequire("game.PVE2023.PVEDonate"):create(self.index)
    if view then
        PopupViewController:addPopupView(view)
    end
   
end

--招募
function PVEMapBridgeTileBtns:recruitment()
   --弹出招募面板
   local view =  Drequire("game.PVE2023.PVERecruitmentCenter"):create(self.index)
   if view then
       PopupViewController:addPopupView(view)
   end
   
end
function PVEMapBridgeTileBtns:record()
    local view =  Drequire("game.PVE2023.PVEMapPoint.PVERecruitmentLogView"):create(self.index)
    if view then
        PopupViewController:addPopupView(view)
    end
    
end

function PVEMapBridgeTileBtns:info()
    local params = {}
	params.title = getLang("52630509")
    params.info = getLang("52630510") 
    if self.isMonsterBase then
        params.title = getLang("52630696")
        params.info = getLang("52630697") 
    end
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function PVEMapBridgeTileBtns:onEnter()
 
  
end

function PVEMapBridgeTileBtns:onExit()
   
end
return PVEMapBridgeTileBtns

