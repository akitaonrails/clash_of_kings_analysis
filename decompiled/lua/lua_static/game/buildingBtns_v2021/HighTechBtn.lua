--[[ 
    贤者之塔
 ]]
local HighTechBtn = class("HighTechBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function HighTechBtn:create(param)
    local btn = HighTechBtn.new(param)
    btn:initBtn()    
    return btn
end
 
function HighTechBtn:initBtn()
    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()

    self:addBtn({
        icon = "science_icon.png",
        text = "146506", -- 146506=研习
        callback = function()
            self:hideSelf()

            local HighTechBookView = Drequire("game.HighTech.HighTechView")
            local view = HighTechBookView.create()
            PopupViewController:call("addPopupInView", view)
        end,
    })

    -- 贤者赐福
    if isFunOpenByKey("saga_tower_science_mission") then
        local sbCtrl = require("game.HighTech.SagaBless.SagaBlessController").getInstance()
        local inSagaTowerMissActi = sbCtrl.inSagaTowerMissActi
        if inSagaTowerMissActi and sbCtrl.isActOutTime == false then
            CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
            self:addBtn({
                icon = "sb_enter_icon.png",
                text = "683380", -- 贤者赐福
                callback = function()
                    self:hideSelf()
                    local view = Drequire("game.HighTech.SagaBless.SagaBlessView"):create()
                    PopupViewController:addPopupInView(view)
                end,
            })
        end
    elseif isFunOpenByKey("activity_new_sage_bp") then
        local abCtrl = require("game.civilization.BlessingNew.ActivityBlessingCtl").getInstance()
        if abCtrl.inSageActi and abCtrl.isActOutTime2 == false then
            local callback = function()
                self:hideSelf()
                local view = Drequire("game.civilization.BlessingNew.ActivityBlessingView"):create(ActivityBlessingType.BLESS_TYPE_2)
                PopupViewController:addPopupInView(view)
            end
            CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
            local titleKey = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", ActivityBlessingType.BLESS_TYPE_2, "name")
            self:addBtn({
                icon = "sb_enter_icon.png",
                text = titleKey,
                callback = callback
            })
        end
    end
    --战绩书
   
    if BattleBookCtl.getInstance():isOpen() then
       CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
        self:addBtn({
            icon = "zhanjishu_icon.png",
            text = "361000",
            btnKey = "BattleBook",
            bindName = "436000_PUW_4",
            callback = function()
                self:hideSelf()
                BattleBookCtl.getInstance():showPopView()
            end,
        })
    end

end

return HighTechBtn
