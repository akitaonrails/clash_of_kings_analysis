-- @Author: yanwei
-- @Date: 2022-02-24 16:44:08
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-24 16:44:08
-- pve 战斗界面
local ThemeGuide_PveBtnView = class('ThemeGuide_PveBtnView', cc.Node)


local  Vec2pos = {
    {cc.p(0, -16)},
    {cc.p(-52, -10),cc.p(52, -10)},
    {cc.p(-107, 6),cc.p(0, -16),cc.p(107, 6)},
    {cc.p(-156, 30),cc.p(-52, -10),cc.p(52, -10), cc.p(156, 30)},
    {cc.p(-200, 60),cc.p(-107, 6),cc.p(0, -16),ccp(107, 6), cc.p(200, 60)},
    {cc.p(-240, 110), cc.p(-156, 30),cc.p(-52, -10),cc.p(52, -10),cc.p(156, 30), cc.p(240, 110)},
    {cc.p(0, 130), cc.p(-240, 110), cc.p(-156, 30),cc.p(-52, -10),cc.p(52, -10),cc.p(156, 30), cc.p(240, 110)},
};


function ThemeGuide_PveBtnView:create()
    local view = ThemeGuide_PveBtnView.new()
    Drequire("game.ThemeGuide.ThemeGuideResCollection.ThemeGuide_PveBtnView_ui"):create(view)
    if view:initView() then
        return view
    end
end
ccb["PveBtnViewOwner"] = ccb["PveBtnViewOwner"] or {}

function ThemeGuide_PveBtnView:initView()
  --  self.control = DungeonController:getInstance()
    --  self.animationManager:runAnimationsForSequenceNamed("FadeOut")
    --  self.animationManager:runAnimationsForSequenceNamed("FadeIn")
    --self.ui.m_toolNode:setVisible(false);
    for  index = 1, 7 do 
        local btnName = "m_btn"..index.."Node"
        self.ui[btnName]:setVisible(false)
    end 
  
    self.ui.m_btn2Node:setVisible(true)
    self.ui.m_btn2Node:setPosition(Vec2pos[1][1])
    self.m_animationManager = ccb["PveBtnViewOwner"]["mAnimationManager"]
    return true
end


function ThemeGuide_PveBtnView:closeView()
    --  self.control = DungeonController:getInstance()
       self.m_animationManager:runAnimationsForSequenceNamed("FadeOut")
end

function ThemeGuide_PveBtnView:openView()
    Dprint("ThemeGuide_PveBtnView: openView")
   self:setVisible(true)
  -- self.ui.m_toolNode:setVisible(false);
   --self.ui.m_nameLabel:setString("");
   self.m_animationManager:runAnimationsForSequenceNamed("FadeIn")
end


function ThemeGuide_PveBtnView:onEnter()

end

function ThemeGuide_PveBtnView:onExit()
    -- body
end

function ThemeGuide_PveBtnView:onBtn2Click()

    Dprint("ThemeGuide_PveBtnView:onBtn2Click")
    self:setVisible(false)
    self:closeView()
end 

return ThemeGuide_PveBtnView