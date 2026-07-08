local CampsiteBtnsConfig = class("CampsiteBtnsConfig", Drequire("game.NightCity.building.NCBtnsConfigBase"))

function CampsiteBtnsConfig:addFunBtn()
    --戒律大厅跳转
    -- local param = {
    --     icon = "night_city_jump_NA.png",
    --     text = "52227020",
    --     callback = function ()
    
    --         CCCommonUtilsForLua.jumpToTarget(1, "439000")
            
    --         self:hideBtnsView()
    --     end
    -- }
    -- table.insert(self.m_dataList, param)

    --对战棋
    if require("game.GameChess.GameChessController").getInstance():isOpen() then
        local param = {
            icon = "icon_battle_chess.png",
            text = "52045222",    --52045222=永夜对战旗
            callback = function ()
                require("game.GameChess.GameChessController").getInstance():showPopView()
                self:hideBtnsView()
            end
        }
        table.insert(self.m_dataList, param)
    end
end

return CampsiteBtnsConfig