
--穹顶二层
local OLegendElfDomeBuffDesView = class("OLegendElfDomeBuffDesView",PopupBaseView)

function OLegendElfDomeBuffDesView:create(parmas)


    local view = OLegendElfDomeBuffDesView.new()
    Drequire("game.OutlandLegend.playAble.ElfDome.OLegendElfDomeBuffDesView_ui"):create(view, 0)
	if view:initView(parmas) == false then
		return nil
	end
  	return view
end

function OLegendElfDomeBuffDesView:ctor()
    

end


function OLegendElfDomeBuffDesView:initView(parmas)
    
    self.ui.m_pLabelName:setString(getLang(parmas.name))
    if parmas.para1 and parmas.para2 then
        self.ui.m_pLabelDes:setString(getLang(parmas.desc,parmas.para1,parmas.para2))
    elseif parmas.para1 then
        self.ui.m_pLabelDes:setString(getLang(parmas.desc,parmas.para1))
    else
        self.ui.m_pLabelDes:setString(getLang(parmas.desc))
    end
    local sf = CCLoadSprite:call("getSF",parmas.icon..".png")
    self.ui.m_pSpriteIcon:setSpriteFrame(sf)
    
    self:registerTouch()
    return true
end

function OLegendElfDomeBuffDesView:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else 
            return self:onTouchEnded(x, y)  
        end
     end
     self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self:registerScriptTouchHandler(touchHandle)
     self:setTouchEnabled(true)
end

function OLegendElfDomeBuffDesView:onEnter()


end 

function OLegendElfDomeBuffDesView:onExit()



end 

function OLegendElfDomeBuffDesView:onTouchBegan( x,y )
    --可解锁
   
    return true  
end 


function OLegendElfDomeBuffDesView:onTouchEnded(x, y)

	if not touchInside(self.ui.m_pLayerTouch, x, y) then
        self:call("closeSelf")
    end

end 

function OLegendElfDomeBuffDesView:onTouchMoved(x, y)

end


return OLegendElfDomeBuffDesView