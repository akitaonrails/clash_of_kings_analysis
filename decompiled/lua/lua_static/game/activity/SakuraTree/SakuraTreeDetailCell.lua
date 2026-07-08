local SakuraTreeDetailCell =
    class(
    "SakuraTreeDetailCell",
    function()
        return cc.Layer:create()
    end
)

SakuraTreeDetailCell.__index = SakuraTreeDetailCell
function SakuraTreeDetailCell:create(idx)
    local ret = SakuraTreeDetailCell.new()
    require("game.activity.SakuraTree.SakuraTreeDetailCell_ui"):create(ret)
    return ret
end

function SakuraTreeDetailCell:refreshCell(info, idx)
    if info.type then
        self.ui.m_energyNode:setVisible(true)
        self.ui.m_armyNode:setVisible(false)
        local str = "4515012"
        if info.type == "2" then str = "4515013" end
        self.ui.m_energyInfo:setString(getLang(str, info.name))
        local now = getTimeStamp()
        self.ui.m_energyTime:setString(CCCommonUtilsForLua:call("timeStampToDHM",tonumber(info.time)))
    else
        self.ui.m_energyNode:setVisible(false)
        self.ui.m_armyNode:setVisible(true)
        self.ui.m_nameTxt:setString(info.name)
        self.ui.m_armyNum:setString(getLang("108557") .. ":" .. info.totalTroops)
        local head = info.pic or "g044"
        head = head .. ".png"
        local uid = info.uid
        local picVer = info.picVer
        local picfraId = info.picfraId
        self.ui.m_icon:removeAllChildren()
        local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 75)
        self.ui.m_icon:addChild(picSpr)
    end
end

function SakuraTreeDetailCell:onEnter()
end

function SakuraTreeDetailCell:onExit()
end

return SakuraTreeDetailCell
