
local FactionMassWarHeadCell = class("FactionMassWarHeadCell",
function()
    return cc.Layer:create()
end
)
FactionMassWarHeadCell.__index = FactionMassWarHeadCell

function FactionMassWarHeadCell:create(icon, uid, picVer, picfraId)
    local view = FactionMassWarHeadCell.new()
    CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_MONSTERLAYERBUST)
	utils.getExtendClass( "Template_ui" ):create(view,"FactionMassWarHeadCell.ccbi",1,nil,true,{} )
    view:initView(icon, uid, picVer, picfraId)
    return view
end

function FactionMassWarHeadCell:initView(m_icon, m_uid, m_picVer, m_picfraId)
    dump("FactionMassWarHeadCell:initView m_icon:"..m_icon.." m_uid:"..m_uid)
    if m_icon ~= "ICON_jiahao" then
        local picSpr =  CCCommonUtilsForLua:call("makeUserHeadIcon", m_uid, m_icon, m_picfraId, m_picVer, 70)
        self.ui.m_iconNode:addChild(picSpr)
    else
        m_icon = "ICON_jiahao.png";
        local iconSpr = CCLoadSprite:createSprite(m_icon)
        self.ui.m_iconNode:addChild(iconSpr)
    end
end

function FactionMassWarHeadCell:onEnter()
    
end

function FactionMassWarHeadCell:onExit()

end

return FactionMassWarHeadCell

