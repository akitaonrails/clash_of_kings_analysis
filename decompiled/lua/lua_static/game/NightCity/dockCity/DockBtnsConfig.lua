-- @Author: yanwei
-- @Date: 2021-05-25 17:38:34
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-25 17:38:34
-- 码头的按钮
local NCBtnsConfigBase = Drequire('game.NightCity.building.NCBtnsConfigBase')
local NCTradeController = require('game.NightCity.control.NCTradeController')
local DockBtnsConfig = class('NCBtnsConfigBase', NCBtnsConfigBase)

function DockBtnsConfig:addFunBtn()
    -- 按钮列表
    -- 贸易

     if CCCommonUtilsForLua:isFunOpenByKey("new_navigation_open") then 
         local NewNavigationCtl = require('game.NewNavigation.NewNavigationCtl'):getInstance()
        if NewNavigationCtl:isOpen() then
            CCLoadSprite:call("loadDynamicResourceByName", "SeaTrade_face")
            local param = {
                icon = "seaTrade_icon.png",
                text = "52247731",    --52226938=航海贸易
                callback = function ()
                     NewNavigationCtl:showPopView(2)
                    self:hideBtnsView()
                end
            }
              table.insert(self.m_dataList, param)
        end
    else 
        if NCTradeController:getInstance():isOpen() then
            local param = {
                icon = "alliances_trade.png",
                text = "52226938",    --52226938=航海贸易
                callback = function ()
                    local tradeView = Drequire('game.NightCity.dockCity.NCTradeView'):create(self.m_buildingKey)
                    PopupViewController:addPopupInView(tradeView)
                    self:hideBtnsView()
                end
            }
            table.insert(self.m_dataList, param)
        end
    end 

    -- 跳转
    local param = {
        icon = "tile_pop_icon20.png",
        text = "103658",    --103658跳转
        callback = function ()
            SceneController:call("gotoScene", SCENE_ID_MAIN)
            self:hideBtnsView()
        end
    }
    table.insert(self.m_dataList, param)
    local NCCircusCtl = require("game.NightCity.dockCity.NCCircusCtl"):getInstance()
    if NCCircusCtl:isOpen() then
        -- 跳转
        local param = {
            guide = "LUA_btn_NCCircus",
            icon = "NCCircus_icon_rukou.png",
            text = "52237594",    --52237594=永夜马戏团
            specialPos = ccp(0,150),
            callback = function ()
                NCCircusCtl:showPopView()
                self:hideBtnsView()
            end
        }
        table.insert(self.m_dataList, param)
    end
end

return DockBtnsConfig
