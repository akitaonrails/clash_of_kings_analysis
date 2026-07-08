--[[ 
    日常奖励界面
 ]]
local BindDefaultData = Drequire("game.SuperBinding.BindDefaultData")
local FeiTestView = class("FeiTestView", PopupBaseView)


function FeiTestView:create(params)
    local view = FeiTestView.new(params)
    Drequire("game.SuperBinding.FeiTestView_ui"):create(view, 8)
    if view:initView() then
        return view
    end
end

function FeiTestView:ctor(params)
    self.initParams = params
     
end

function FeiTestView:initView()
    


    self.binding  = Drequire("game.SuperBinding.Class_binding"):create(self)
    
    local tmp = {}
    tmp.atOnce = true 
    tmp.nodeType = BindDefaultData.NodeType.CCSPRITE
    tmp.actionType = BindDefaultData.SpriteAction.SETSCALE
    tmp.value = {scale = 1}
    
    self.binding:setBindTableVale("m_pSprite",tmp,self.ui.m_pSprite)
    self.bindingTbale =  self.binding:bind()
    
    return true
end

function FeiTestView:onEnter()
   
end

function FeiTestView:onExit()
   
end

function FeiTestView:onCleanup()

end

function  FeiTestView:addTest() 
    
   --  self.ui.m_pSprite:setScale(2)
    
    dump(BindDefaultData.SpriteAction.Scale,"BindDefaultData.SpriteAction.Scale")
    local tmp = {}
    tmp.atOnce = true 
    tmp.nodeType = BindDefaultData.NodeType.CCSPRITE
    tmp.actionType = BindDefaultData.SpriteAction.SETSCALE
    tmp.value = {scale = 2}
    self.bindingTbale["m_pSprite"] = tmp      
end


return FeiTestView
