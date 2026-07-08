--[[ 
    火器营
 ]]
local SkyLandBtn = class("SkyLandBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function SkyLandBtn:create(param)
    local btn = SkyLandBtn.new(param)
    btn:initBtn()    
    return btn
end
 
function SkyLandBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()

    --天空之境
    if CCCommonUtilsForLua:isFunOpenByKey("sky_on") 
    and CCCommonUtilsForLua:isFunOpenByKey("sky_door_nolimit") and not isCrossServerNow() then
        cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/dungeon_bg_face.plist')
        self:addBtn({
            icon = require("game.TheHeavens.TheHeavensController").getInstance():getBuildBtnFrame(),
            text = '52027120',  --52027120=天空之境
            btnKey = "heaven",
            needGuide = true,
            bindName = "445000_PUW_2",
            callback = function()
                self:hideSelf()
                local view = Drequire("game.TheHeavens.TheHeavensMainView"):create()
                PopupViewController:addPopupInView(view)
            end,
        })

        if CCCommonUtilsForLua:isFunOpenByKey("skyLand_opti2") then
            local skyGuideIdx = CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_guide_new", "k1")
            if not string.isNilOrEmpty(skyGuideIdx) then
                LuaScriptGuideController:getInstance():push(skyGuideIdx)
            end
        end
    end
    -- pve 英雄之路
    if DungeonController:getInstance():isOpen() then
        -- CCLoadSprite:call("loadDynamicResourceByName", "dungeon_face")
        cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/dungeon_face.plist')
        self:addBtn({
            icon = 'pve_icon.png',
            text = '52441221',
            btnKey = "dungeon",
            needGuide = true,
            callback = function()
                self:hideSelf()
                local view = Drequire("game.dungeon.DungeonListView"):create()
                PopupViewController:addPopupInView(view)
            end,
        })
    end

    --不稳定智慧商店
    if CCCommonUtilsForLua:isFunOpenByKey("unstable_atom_mall") and not isCrossServerNow() then
        local callback = function ()
            local view = Drequire("game.shop.UnstableShop.UnstableShopView"):create()
            PopupViewController:addPopupInView(view)
        end
        self:addBtn({
            icon = "icon_UnstableShop.png",
            text = "52045668",
            bindName = "445000_PUW_4",
            callback = callback
        })
    end

end

return SkyLandBtn