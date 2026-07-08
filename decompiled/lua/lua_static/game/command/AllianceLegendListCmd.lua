local AllianceLegendListCmd = class("AllianceLegendListCmd", LuaCommandBase)
function AllianceLegendListCmd.create(name)
    MyPrint("AllianceLegendListCmd.create")
    local ret = AllianceLegendListCmd.new()
    ret:initWithName("alliancebounty.openUI")
    return ret
end

function AllianceLegendListCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("AllianceLegendListCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    CCSafeNotificationCenter:postNotification("alliance_legend_quest_refresh", params)

    local isViewOpen = AllianceLegendManager.getInstance().isViewOpen --初始值为false,可以添加界面
    if not isViewOpen then
        local view = Drequire("game.AllianceLegend.AllianceLegendMainView"):create()
        PopupViewController:call("addPopupInView", view)
    end

    return true
end


return AllianceLegendListCmd