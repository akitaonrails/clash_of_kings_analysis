--[[ 
    龙语神殿
]]

local KnightBtn = class("KnightBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function KnightBtn:create(param)
    local btn = KnightBtn.new(param)
    btn:initBtn()    
    return btn
end
 
function KnightBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    --龙晶
    self:addDragonglassBtn()

    -- 龙韵石
    self:addBtn({
        icon = "dragon_grapheme_stone.png",
        text = "160298", -- 160298=龙韵石
        callback = function()
            self:hideSelf()

            if isFunOpenByKey("dl_stones") then
                local view = myRequire("game.CommonPopup.Knight.BedgeComposeView"):create(1)
                PopupViewController:addPopupInView(view)
            else
                CCCommonUtilsForLua:call("flyHint", "", "", _lang("160266"));
            end     
        end,
    })

    -- 龙语
    self:addBtn({
        icon = "dragon_words.png",
        text = "160297", -- 160297=龙语
        btnKey = "knight",
        needGuide = true,
        callback = function()
            self:hideSelf()

            if isFunOpenByKey("dl_words") then
                if CCCommonUtilsForLua:isFunOpenByKey("new_dragon_words") then
                    local view = Drequire("game.CommonPopup.Knight.KnightListViewNew"):create()
                    PopupViewController:addPopupInView(view)
                else
                    local view = Drequire("game.CommonPopup.Knight.KnightListView"):create()
                    PopupViewController:addPopupInView(view)
                end 
                
            else
                CCCommonUtilsForLua:call("flyHint", "", "", _lang("160266"));
            end
        end,
    })

    -- 新龙语按钮展示条件：怀旧服需要额外判断开服时间解锁条件，非怀旧服只判断功能开关
    local showDragonSpell = false
    if isFunOpenByKey("dragon_spell") then
        if GlobalDataCtr.checkIsGreenServer() then
            local scatter = require("unlock_system.UnlockConditionSettingStore").getScatterByName("dragon_spell_unlock_condition")
            showDragonSpell = scatter ~= "" and require("unlock_system.UnlockController").getInstance():checkWithDetail({ scatter_spec_detail = scatter })
        else
            showDragonSpell = true
        end
    end
    if showDragonSpell then
        self:addBtn({
            icon = "longyu_icon_longyumige.png",
            text = "52660802", -- 160297=龙语
            btnKey = "knight",
            needGuide = true,
            callback = function()
                self:hideSelf()
                local view = Drequire("game.CommonPopup.DLSCode.ui.DLSCodeView"):create()
                PopupViewController:addPopupInView(view)  
            end,
        })
    end
end

function KnightBtn:addDragonglassBtn()
    --龙晶
    local isOpenLongJing = false
    local sw = GlobalData:call("shared"):getProperty("dragonglass_control")
    if sw == "" or sw == "0" then
        isOpenLongJing = false
    elseif sw == "1" then
        isOpenLongJing = true
    else
        isOpenLongJing = CCCommonUtilsForLua:call("checkVersion", sw)
    end

    if FunBuildController:call("getMainCityLv") < 15 then
        isOpenLongJing = false
    end

    if isOpenLongJing then
        local callback = function()
            self:hideSelf()

            local colorPage = 1
            local uuid = EquipmentController:call("FindOnEquipBySite", 6)
            local tinfo = EquipmentController:call("getMyEquipInfoByUuid", uuid)
            if tinfo then
                colorPage = tinfo:call("getColor")
            end

            local view = Drequire("game.longjing.EquipLongjingView"):create(colorPage)
            PopupViewController:addPopupInView(view)
        end
        self:addBtn({
            icon = "icon_longJingShop.png",
            text = "111652",
            btnKey = "longjing",
            needGuide = true,
            callback = callback
        })
    end
end

return KnightBtn