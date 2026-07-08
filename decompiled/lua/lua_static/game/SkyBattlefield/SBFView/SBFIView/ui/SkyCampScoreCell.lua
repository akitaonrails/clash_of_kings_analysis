--阵营战争详情
local SkyCampScoreCell = class("SkyCampScoreCell", function()
    return  CCLayer:create()
end)

local ccud = cc.UserDefault:getInstance()

local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
function SkyCampScoreCell:ctor()

end

function SkyCampScoreCell:create()
    local view = SkyCampScoreCell.new()
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face3")	
    Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyCampScoreCell_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function SkyCampScoreCell:initView()
   
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)


    return true
end

function SkyCampScoreCell:upDataView(data)
   local camp_bg = {"tiankongzhanchangzhandoushuzhi02","tiankongzhanchangzhandoushuzhi04","tiankongzhanchangzhandoushuzhi01","tiankongzhanchangzhandoushuzhi03"}
   local camp_flag = {"tiankongzhanchangzhandoushuzhi06","tiankongzhanchangzhandoushuzhi10","tiankongzhanchangzhandoushuzhi12","tiankongzhanchangzhandoushuzhi08"}
   local camp_score = {"tiankongzhanchangzhandoushuzhi05","tiankongzhanchangzhandoushuzhi09","tiankongzhanchangzhandoushuzhi11","tiankongzhanchangzhandoushuzhi07"}
   self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", camp_bg[tonumber(data.side)]..".png"))
   self.ui.m_campIcon:setSpriteFrame(CCLoadSprite:call("loadResource", camp_flag[tonumber(data.side)]..".png"))
   self.ui.m_scoreIcon:setSpriteFrame(CCLoadSprite:call("loadResource", camp_score[tonumber(data.side)]..".png"))

  
   if data.otherScore and data.otherScore ~= "0" then
		self.ui.m_scoreLab:setString(CC_ITOA_K(tonumber(data.score)+ tonumber(data.otherScore)))
   else
		self.ui.m_scoreLab:setString(CC_ITOA_K(tonumber(data.score)))
   end

    --local campName = SBFCampCtrl.getInstance():getCampName(data,data.angleType)
 
    self.ui.m_campLab:setString(getLang("52661092")..(tonumber(data.campId)+1))
end

function SkyCampScoreCell:onTouchBegan(x, y) 
    
    -- if isTouchInside(self.ui.m_pControlButton4, ccp(x, y)) then return  false end
 
    return false
end 


function SkyCampScoreCell:onTouchEnded(x, y)  
    

end
 
function SkyCampScoreCell:onEnter()
    
end

function SkyCampScoreCell:onExit()
    --self:closeSchedule()
end


return SkyCampScoreCell