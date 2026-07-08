--[[ 
    火器营
 ]]
local ArtilleryBtn = class("ArtilleryBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function ArtilleryBtn:create(param)
    local btn = ArtilleryBtn.new(param)
    btn:initBtn()    
    return btn
end
 
function ArtilleryBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()

    self:addBtn({
        icon = "artilleryProduce.png",
        text = "9490004", -- 9490004=生产
        callback = function()
            self:hideSelf()

            local view = Drequire("game.artillery.ArtilleryProduceView"):create(self.buildKey)
	        PopupViewController:addPopupInView(view) 
        end,
    })
end

return ArtilleryBtn