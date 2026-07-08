---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 祝福值选择视图Node
---------------------------------------------------------------------------------------------
local PveEntranceSelectNode = class("PveEntranceSelectNode", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEntranceSelectNode:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveEntranceSelectNode.ccbi",0,viewSize,true,{
        'onClickAdd', 'onClickSelect'
    })
    self.m_pveEntranceMgr = PveEntranceMgr.getInstance()
    self.m_commond = self.m_pveEntranceMgr:getEntranceCommod()
    self.m_query = self.m_pveEntranceMgr:getEntranceQuery()
    self.ui.m_addBtn:setSwallowsTouches(false)
    self.ui.m_selectBtn:setSwallowsTouches(false)
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveEntranceSelectNode:refreshCell(info, idx)
    self.m_info = info
    self.m_parentView = info.parentView
    local nodeData = info.nodeData
    self.m_idx = idx
    self.ui.m_scoreLabel:setString(" " .. nodeData.convertPower)
    self.ui.m_addNode:setVisible(not nodeData.funData.obtain)
    self.ui.m_scoreNode:setVisible(nodeData.funData.obtain)
    self.ui.m_selectNode:setVisible(nodeData.funData.obtain)
    self.ui.m_sprCheck:setVisible(self.m_parentView:checkSelected(nodeData.id))
    self.ui.m_upSpr:setVisible(nodeData.funData.obtain and atoi(nodeData.convertPower) > self.m_query:getCurConvertPower())
    self.ui.m_selectBtn:setVisible(nodeData.funData.obtain)
    CCCommonUtilsForLua:setSpriteGray(self.ui.m_cellBg, not nodeData.funData.obtain)
    -- type 1:英雄，2:龙
    local convert_type = nodeData.subData.type
    if convert_type == '1' then
        local heroInfo = nodeData.funData
        local heroNeedPieces = string.split(tostring(heroInfo.need_pieces), ";")
        self.ui.m_nameLabel:setString(getLang(heroInfo.name))
        local spr = HeroManager.createHeroHead(heroInfo.id)
        spr:setScale(1.2)
        CCCommonUtilsForLua:setSpriteGray(spr, not nodeData.funData.obtain)
        self.ui.m_headNode:removeAllChildren()
        self.ui.m_headNode:addChild(spr)
    elseif convert_type == '2' then
        self.ui.m_nameLabel:setString(getLang(nodeData.funData.name))
        local spr = utils.getSafeSprite(nodeData.funData.headPic, nodeData.funData.headPic)
        CCCommonUtilsForLua:setSpriteGray(spr, not nodeData.funData.obtain)
        self.ui.m_headNode:removeAllChildren()
        self.ui.m_headNode:addChild(spr)
    end
end
---------------------------------------------------------------------------------------------
-- onClickSelect -- 点击选择
---------------------------------------------------------------------------------------------
function PveEntranceSelectNode:onClickSelect()
    self.m_parentView:setSelectId(self.m_info.nodeData.id)
end
---------------------------------------------------------------------------------------------
-- onClickAdd -- 点击获取
---------------------------------------------------------------------------------------------
function PveEntranceSelectNode:onClickAdd()
    local nodeData = self.m_info.nodeData
    local convert_type = nodeData.subData.type
    if convert_type == '1' then
        local heroInfo = nodeData.funData
        local heroNeedPieces = string.split(tostring(heroInfo.need_pieces), ";")
        local itemId = heroNeedPieces[1]
        if itemId ~= "" then
            -- 是否使用新的获取更多来显示
            local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId, tostring(heroInfo.id))
            if view then
                PopupViewController:addPopupView(view)
            end
        end
    elseif convert_type == '2' then
        local itemId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", nodeData.funData.baseId, "egg_id")
        if itemId ~= "" then
            local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
            if view then
                PopupViewController:addPopupView(view)
            end
         end
    end
end
return PveEntranceSelectNode

