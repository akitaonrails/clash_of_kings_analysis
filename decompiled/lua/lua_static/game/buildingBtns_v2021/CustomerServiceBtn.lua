--[[
    客服中心
]]

local CustomerServiceBtn = class("CustomerServiceBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function CustomerServiceBtn:create(param)
    local btn = CustomerServiceBtn.new(param)
    btn:initBtn()    
    return btn
end
 
function CustomerServiceBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    if isFunOpenByKey("client_service_center_building") then
        -- 联系客服
        self:addBtn({
            icon = "icon_contactCenter.png",
            text = "101204", -- 101204=联系客服
            callback = function()
                self:hideSelf()

                FaqHelper:call("getInstance"):call("showFaqHome")
            end
        })
    end
end

return CustomerServiceBtn