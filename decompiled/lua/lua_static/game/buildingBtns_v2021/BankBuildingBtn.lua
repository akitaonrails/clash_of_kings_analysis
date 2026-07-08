--银行
local BankBuildingBtn = class("BankBuildingBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function BankBuildingBtn:create(param)
    local btn = BankBuildingBtn.new(param)
    btn:initBtn()    
    return btn
end

function BankBuildingBtn:initBtn()
    self.buildId = "438000"

    -- 详情
    self:addDetailBtn()

    self:addBtn({
        icon = "icon_investment.png",
        text = "149328", -- 149328=投资
        callback = function()
            BankController:getInstance():openBankView()
        end,
    })

    local callback4 = function()
        local buildKey = self.buildId
        self:hideSelf()
        local view = Drequire("game.Bank_new.BankFinanceView"):create()
        PopupViewController:call("addPopupView", view)
    end
    self:addBtn({
        icon = "item676.png",
        text = "660922", -- 660922=精选理财
        callback = callback4,
    })
end

return BankBuildingBtn
