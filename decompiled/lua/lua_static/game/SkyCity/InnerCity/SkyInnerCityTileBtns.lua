
--点击装饰品弹出
local superClass = Drequire("game.PVE2023.PVEMapTileBaseBtns")
local SkyInnerCityTileBtns = class('SkyInnerCityTileBtns', superClass)

local SkyCityBagController = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
local SkyCityOrnamentController = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
local SkyInnerCityCtrl = require("game.SkyCity.InnerCity.SkyInnerCityCtrl").getInstance()

function SkyInnerCityTileBtns:create(params)
    local tile = SkyInnerCityTileBtns.new(params)
    if tile:initView() then
        return tile
    end
end

function SkyInnerCityTileBtns:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "PVE2023_face")
    self.m_nodeFrame:setVisible(false)
    self.m_sprFrame:setVisible(true)
    self.m_resourceNode:setVisible(false)
    self:resetPosition(1, {cc.p(0, -136)})
    self:resetPosition(4, {cc.p(-136, 10),cc.p(-85, -108), cc.p(85, -108), cc.p(136, 10)})
    self:resetArrowPosition(4, {cc.p(120, 66),cc.p(105, 100), cc.p(30, 100), cc.p(13, 66)})
    self:resetArrowRotation(4, {0,-45, -135, -180})
    return true
end

function SkyInnerCityTileBtns:onShow()
    self:initBtns()
    self.tileBg = CCLoadSprite:createSprite("SC_IC_tile.png")
    self.tileBg:setPosition(ccp(0, 0))
    self.m_nodeBtns:addChild(self.tileBg)
    -- self.tileBg:setVisible(not self.index.isDecoration)
    self.tileBg:setVisible(false)
    self:setVisible(true)
    self.m_toolNode:setScale(0)
    local scale_to = cc.ScaleTo:create(0.1,1,1)
    self.m_toolNode:runAction(cc.Sequence:create(scale_to))
    local tile = SkyInnerCityCtrl.tileTbl[self.index.tileIndex] or nil 
    if tile then
        tile:updataPicOpacity(255)
    end
end

function SkyInnerCityTileBtns:addFunBtn()
    local FUN_LIST = {
        [1] = function() self:place() end,
        [2] = function() self:retract() end,
        [3] = function() self:info() end,
        [4] = function() self:move() end,
        [5] = function() self:rePlace() end,
        [6] = function() self:flipOver() end,
    }
    
    local TILE_BTNS_CONFIG = {
        [1] = {
            scale = 0.9,
            icon = {"tile_pop_icon26.png"},
            text = {"10200271"},
            callback = {FUN_LIST[1]},
        },
        [2] = {
            scale = 0.9,
            icon = {"SC_IC_icon_shouhui.png", "tile_pop_icon11.png", "SC_IC_icon_yidong.png", "SC_IC_icon_tihuan.png"},
            text = {"103667", "115885", "139082", "111693"},
            callback = {FUN_LIST[2], FUN_LIST[3], FUN_LIST[4], FUN_LIST[5]}
        },
        [3] = {
            scale = 0.9,
            icon = {"tile_pop_icon11.png"},
            text = {"115885"},
            callback = {FUN_LIST[3]}
        },

        [4] = {
            scale = 0.9,
            icon = {"SC_IC_icon_shouhui.png", "tile_pop_icon11.png", "SC_IC_icon_yidong.png", "SC_IC_icon_tihuan.png","SC_IC_icon_fanzhuan.png"},
            text = {"103667", "115885", "139082", "111693","52802713"},
            callback = {FUN_LIST[2], FUN_LIST[3], FUN_LIST[4], FUN_LIST[5], FUN_LIST[6]}
        },

    }

    if self.index then
        local configIndex = 0
        if SkyCityOrnamentController:isOthersInnerCity() then -- 其他玩家
            configIndex = self.index.isDecoration and 3 or 0
        else
            if CCCommonUtilsForLua:isFunOpenByKey("skyCity_flipOver_open")  then
                configIndex = self.index.isDecoration and 4 or 1
            else 
                configIndex = self.index.isDecoration and 4 or 1
            end 
            configIndex = self.index.isDecoration and 4 or 1
        end

        local config = TILE_BTNS_CONFIG[configIndex]
        if table.isNilOrEmpty(config) then
            return
        end
        for k=1, #config.icon do
            self:addBtn({
                scale = config.scale,
                icon = config.icon[k],
                text = config.text[k],
                callback = config.callback[k]
            })
        end
    end
end

--翻转
function SkyInnerCityTileBtns:flipOver()
    local uuid =  self.index.d_data.uuid
    SkyCityOrnamentController:new_flip(uuid)
    self:removeFromParent()
end 
function SkyInnerCityTileBtns:place()
    local tileIndex = self.index.tileIndex
    local callback = function(data)
       -- SkyCityOrnamentController:
       if isFunOpenByKey("sky_decoration_new") then 
        local tbl = {
            beginMoveIndex = tileIndex,
            mode = 3,
            placeData = data
        }
        gNotifierCenter:trigger("SkyInnerCityView:beginMove", tbl)
       else
         SkyCityOrnamentController:reqPlace(tileIndex, data.uuid)
       end 
        

       -- 
    end
    SkyCityBagController:openBagView(1, callback)
    self:removeFromParent()
end

function SkyInnerCityTileBtns:getIndex()
    return self.index.parentTileIndex and self.index.parentTileIndex or self.index.tileIndex
end 
function SkyInnerCityTileBtns:retract()
    local tileIndex = self:getIndex()
    SkyCityOrnamentController:reqRetract(tileIndex)
    self:closeView()
end

function SkyInnerCityTileBtns:info()
    if not table.isNilOrEmpty(self.index.d_data) then
        SkyCityOrnamentController:openOrnamentInfoView(self.index.d_data, not SkyCityOrnamentController:isOthersInnerCity())
    end
    
    self:closeView()
end

function SkyInnerCityTileBtns:move()
    local tbl = {
        beginMoveIndex = self.index.parentTileIndex,
        mode = 2,
        placeData = self.index
    }
    gNotifierCenter:trigger("SkyInnerCityView:beginMove", tbl)
    self:closeView()
end

function SkyInnerCityTileBtns:rePlace()
    if isFunOpenByKey("sky_decoration_new") then 
        local  tileIndex = self.index.parentTileIndex
        local   oldPlaceData = self.index
        local callback = function(data)
             local tbl = {
                 beginMoveIndex = tileIndex,
                 mode = 4,
                 placeData = data,
                 oldData  = oldPlaceData,
             }
            gNotifierCenter:trigger("SkyInnerCityView:beginMove", tbl)
        end 
        
        SkyCityBagController:openBagView(1, callback)
        self:removeFromParent()
    
    else 
        self:place()
    end 
    
end

function SkyInnerCityTileBtns:closeView()
    local tile = SkyInnerCityCtrl.tileTbl[self.index.tileIndex] or nil 
    if tile and not self.index.isDecoration then
        tile:updataPicOpacity(0)
    end
    self:onHide()
end

function SkyInnerCityTileBtns:onEnter()
    
end

function SkyInnerCityTileBtns:onExit()
    self:closeView()
end

return SkyInnerCityTileBtns

