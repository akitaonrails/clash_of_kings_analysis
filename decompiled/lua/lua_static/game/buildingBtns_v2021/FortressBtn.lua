--[[
    文明堡垒
]]

local FortressBtn = class("FortressBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function FortressBtn:create(param)
    local btn = FortressBtn.new(param)
    btn:initBtn()    
    return btn
end
 
function FortressBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    if isFunOpenByKey("civilization_fortress_extend") then
        -- 增益
        self:addBtn({
            icon = "tile_pop_icon20.png",
            text = "104953", -- 104953=增益
            callback = function()
                self:hideSelf()

                -- 打开文明堡垒增益
                if isFunOpenByKey("civilization_fortress_extend") then
                    local view = Drequire("game.CivFortress.CivFortressStatusView"):create()
                    PopupViewController:addPopupInView(view)
                end
            end
        })

        -- 判断文明堡垒是否放置
        local status = CivFortressController:getCivFortressStatus()
        if status ~= 0 then
            -- 修建堡垒
            self:addBtn({
                icon = "hammer1.png",
                text = "310226", -- 310226=修建堡垒
                callback = function()
                    self:hideSelf()
                    
                    --【Awen】打开文明堡垒分城主界面
                    CivFortress2Controller:fireCommonEvent("openMainView")
                end,
            })

            if status > 1  and FunBuildController:call("getFunBuildForCivByPos", 100) == nil then
                FunBuildController:call("reqCivFortressInfo")
            end

            -- 查看
            self:addBtn({
                icon = "tile_pop_icon11.png",
                text = "115018", -- 115018=查看
                callback = function()
                    self:hideSelf()
                    
                    if CivFortressController:getCivFortressStatus() ~= 0 then
                        CivFortressController:fireCommonEvent("placeOrViewCivFortrss")
                    else
                        CCLoadSprite:call("loadDynamicResourceByName", "TrainingTroop_face")
                        local view = Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedView").create()
                        PopupViewController:addPopupInView(view)
                    end
                end,
            })
        else
            -- 放置堡垒
            self:addBtn({
                icon = "tile_pop_icon26.png",
                text = "111525", -- 111525=放置
                callback = function()
                    self:hideSelf()

                    CivFortressController:fireCommonEvent("placeOrViewCivFortrss")
                end
            })
        end

        -- 坚守壁垒
        local CivilizationTimeLimitedController = require('game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedController')
        if CivilizationTimeLimitedController.getInstance():isOpen() then
            self:addBtn({
                icon = "icon_trainingTroops.png",
                text = "182115", -- 182115=坚守壁垒
                callback = function()
                    self:hideSelf()

                    local CivilizationTimeLimitedController = require('game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedController')
                    if CivilizationTimeLimitedController.getInstance():isOpen() then
                        CCLoadSprite:call("loadDynamicResourceByName", "TrainingTroop_face")
                        local view = Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedView").create()
                        PopupViewController:addPopupInView(view)
                    end
                end
            })
        end
    end

    -- 扩建
    self:addExtensionBtn()
end

return FortressBtn