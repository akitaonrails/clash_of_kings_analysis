-------------------------------------------- OnePurchaseRecordCell Start --------------------------------------------
local OnePurchaseRecordCell = class("OnePurchaseRecordCell", function()
    return cc.Layer:create()
end)

function OnePurchaseRecordCell:create(idx)
    local ret = OnePurchaseRecordCell.new()
    Drequire("game.activity.OnePurchaseActivity.OnePurchaseRecordCell_ui"):create(ret)
    return ret
end

function OnePurchaseRecordCell:refreshCell(info , idx)
	dump(info , "OnePurchaseRecordCell refreshCell")
end

function OnePurchaseRecordCell:onEnter()
end

function OnePurchaseRecordCell:onExit()
end

-------------------------------------------- OnePurchaseRecordCell End --------------------------------------------

return OnePurchaseRecordCell