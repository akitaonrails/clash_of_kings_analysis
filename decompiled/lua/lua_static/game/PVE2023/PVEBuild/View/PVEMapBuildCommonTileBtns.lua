
--点击通用建筑弹出
local superClass = Drequire("game.PVE2023.PVEMapTileBaseBtns")
local PVEMapBuildCommonTileBtns = class('PVEMapBuildCommonTileBtns', superClass)
-- local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
-- local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()

function PVEMapBuildCommonTileBtns:create( index )
    local tile = PVEMapBuildCommonTileBtns.new(index)
    if tile:initView(index) then
        return tile
    end
end

function PVEMapBuildCommonTileBtns:initView( index )
   
    self.index = index

    return true
end

function PVEMapBuildCommonTileBtns:addFunBtn()
	local instance =  PVEMapController:call("getInstance")
    local cityInfo = instance:call("getCityInfoByIndex",  self.index)
    local luaMap = cityInfo:call("getLuaMap")
    -- local buildState = luaMap.buildState
    local buildModuleId = luaMap.buildModuleId 
    local carrierConfigId = luaMap.carrierConfigId
    
    local moduleType = luaMap.moduleType 
    self.model = require(PVEMapBuildCtl:getModelByModuelType(moduleType)):create()
    local params = {
        index = self.index,
        moduleType = moduleType,
        buildModuleId = buildModuleId,
    }
    -- local moduelConfig = self.model:getConfig(buildModuleId)
    local extParams = self.model:getFunsExtParams(carrierConfigId)
    local icons = self.model:getTileBtnIcons(buildModuleId)
    local names = self.model:getTileBtnNames(buildModuleId)
    local funs = self.model:getTileBtnFuns()
    for k, v in ipairs(icons or {}) do
        if not table.isNilOrEmpty(extParams) 
        and not table.isNilOrEmpty(extParams[k]) then
            for key, value in pairs(extParams[k]) do
                params[key] = value
            end
        end
        self:addBtn({
            icon = string.format("%s.png", v),
            text = names[k] or "",
            callback = function ()
                local view = Drequire(funs[k]):create(params)
                if view then
                    PopupViewController:addPopupView(view)
                end
                self:onHide()
            end
        })
    end
end

function PVEMapBuildCommonTileBtns:closeView()
    self:onHide()
end

function PVEMapBuildCommonTileBtns:onEnter()
    registerScriptObserver(self, self.closeView, 'MsgPVEMapPointRefresh')  
end

function PVEMapBuildCommonTileBtns:onExit()
    unregisterScriptObserver(self, "MsgPVEMapPointRefresh")
end
return PVEMapBuildCommonTileBtns

