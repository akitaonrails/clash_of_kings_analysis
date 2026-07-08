--[[
    WonderBtn
    奇迹
]]
local WonderBtn = class("WonderBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function WonderBtn:create(param)
    local btn = WonderBtn.new(param)
    btn:initBtn()    
    return btn
end
 
function WonderBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()


    if CCCommonUtilsForLua:isFunOpenByKey('magic_weapon') then
        CCLoadSprite:call("loadDynamicResourceByName", "MagicWeapon_face")
        self:addBtn({
            icon = "rukou_icon_shenqi.png",
            text = "53110402", -- 上古神器
            callback = function (  )
                if DynamicResourceController2:call("checkDynamicResource", "MagicWeapon_face") then
                    self:hideSelf()
                    require("game.MagicWeapon.MagicWeaponController").getInstance():openMagicWeaponView()
                else
                    DynamicResourceController2:call("bringFront", "MagicWeapon_face")
		            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
                end
            end,
        })
    end

    -- 奇迹光耀
    if isFunOpenByKey("miracle_buff") then
        self:addBtn({
            icon = "icon_miracle_guangyao.png",
            text = "160582",    --160582=奇迹光耀
            callback = function()
                self:hideSelf()
                
                local view = Drequire("game.FangJianBei.FangJianBeiView"):create()
                PopupViewController:addPopupInView(view)
            end
        })
    end


    self:addExtensionBtn()
end

return WonderBtn