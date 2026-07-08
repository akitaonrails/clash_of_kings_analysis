-- @Author: yanwei
-- @Date: 2021-07-19 10:24:16
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-19 10:24:16
-- 建筑按钮
local NCBtnsConfigBase = Drequire('game.NightCity.building.NCBtnsConfigBase')
local NCPetBtnsConfig = class('NCBtnsConfigBase', NCBtnsConfigBase)

function NCPetBtnsConfig:initData()
    NCPetController:getInstance():loadRes()
    -- 打点 点击建筑
    -- LogController:postEventLog(LOG_NCPET_CLICKBUILD)
    
    local param = {
        guide = "LUA_btn_NightPet",
        icon = "NCPet_icon_pet.png",
        text = "52236982",    --52236982=魔宠
        callback = function ()
            local view = Drequire('game.NightCity.nightPet.view.NCPetListView'):create()
            PopupViewController:addPopupInView(view)
            self:hideBtnsView()
        end
    }
    table.insert(self.m_dataList, param)

    local param = {
        guide = "LUA_btn_NightPetCompose",
        icon = "NCPet_icon_compose.png",
        text = "52236983",    --52236983=魔宠契约
        callback = function ()
            require("game.NightCity.nightPet.NCPetConTract.NCPetConTractCtl").getInstance():showPopView()
            self:hideBtnsView()
        end
    }
    table.insert(self.m_dataList, param)

    local param = {
        guide = "LUA_btn_NightPetCall",
        icon = "NCPet_icon_call.png",
        text = "52236984",    --52236984=契约召唤
        callback = function ()
            require("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallCtl").getInstance():showPopView()
            self:hideBtnsView()
        end
    }
    table.insert(self.m_dataList, param)

    local param = {
        guide = "LUA_btn_NightPetTrainning",
        icon = "NCPet_icon_trainning.png",
        text = "52236985",    --52236985=训练所
        callback = function ()
            require("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningCtl").getInstance():showPopView()
            self:hideBtnsView()
        end,
        getRedCnt = function ()
            return require("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningCtl").getInstance():getRedCnt()
        end
    }
    table.insert(self.m_dataList, param)
 

end

return NCPetBtnsConfig
