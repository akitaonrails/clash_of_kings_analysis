-------------------------------------------- OnePurchaseBoxCell Start --------------------------------------------
local OnePurchaseBoxCell = class("OnePurchaseBoxCell", function()
    return cc.Layer:create()
end)

function OnePurchaseBoxCell:create(idx)
    local ret = OnePurchaseBoxCell.new()
    Drequire("game.activity.OnePurchaseActivity.OnePurchaseBoxCell_ui"):create(ret)
    return ret
end

function OnePurchaseBoxCell:refreshCell(info , idx)
	dump(info , "OnePurchaseBoxCell refreshCell")
end

function OnePurchaseBoxCell:onEnter()
end

function OnePurchaseBoxCell:onExit()
end

-------------------------------------------- OnePurchaseBoxCell End --------------------------------------------

return OnePurchaseBoxCell