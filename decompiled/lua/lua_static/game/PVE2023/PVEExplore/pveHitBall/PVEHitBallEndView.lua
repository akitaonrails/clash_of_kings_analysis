---欢乐碎碎球 结算界面
local PVEHitBallEndView = class("PVEHitBallEndView", function( )
	  return PopupBaseView:create()
end)

local Utils = Drequire('game.formationTrain.utils.Utils')
function PVEHitBallEndView:ctor(ctlInstance)
     self.controller = ctlInstance
end

function PVEHitBallEndView:create(ctlInstance)
	
	local view = PVEHitBallEndView.new(ctlInstance)
	Drequire("game.PVE2023.PVEExplore.pveHitBall.PVEHitBallEndView_ui"):create(view, 0)

	if view:initNode() then return view end
end

function PVEHitBallEndView:initNode( )
	
	local resKey = self.controller:getResKey()
    local ani = Utils.createSpine( resKey.."_result","animation")
    if ani then
        self.ui.m_nodeAni:addChild(ani)
    end
	local params ={}
	params.tblParticles ={"xinjiesuanlizi.plist"}
	params.tblPositions = {cc.p(0,0)}
	params.isCreateNewParNode = true
	params.scale =1
	self.ui.m_nodeLizi:addChild(createParticlesNode(params))
	
	return true
end
function PVEHitBallEndView:refreshUI()
	local rewards = {}
	local result = self.controller.results
	if result.rewardArr and next(result.rewardArr)~= nil then
		for i, v in ipairs( result.rewardArr) do
			local index = math.ceil(i / 5) 
			if not rewards[index] then
				rewards[index] = {}
			end
			
			table.insert(rewards[index],v)
		end
	end
	
    for i = 1,4 do
		local ballid = self.controller.ballIds[i]
		self.ui["m_node"..i]:setVisible(ballid ~= nil)
	   if ballid then
			local pic = CCLoadSprite:createSprite(self.controller.ballsConfig[ballid].pic)
			pic:setScale(0.5)
			self.ui["m_nodeitem"..i]:addChild(pic)
			self.ui["m_lbNum"..i]:setString(result.infoDic.balls[ballid])
		end
	end
	
	if #rewards > 0 then
		self.ui:setTableViewDataSource("m_listTableView", rewards)
    end
    self.ui.m_lbScore:setString(result.infoDic.par)
end


function PVEHitBallEndView:onClickClose( ... )
	if self.controller.results and self.controller.results.rewardArr  and #self.controller.results.rewardArr > 0 then
		createTableFlyReward(self.controller.results.rewardArr )
	end
   
    PopupViewController:call("removeAllPopupView")
    self.controller.results = {}
end 
function PVEHitBallEndView:onEnter( ... )
	-- body	
    registerScriptObserver(self, self.refreshUI, "PVEHitBallEndView_refresh")
end
function PVEHitBallEndView:onExit( ... )
	-- body
	unregisterScriptObserver(self, "PVEHitBallEndView_refresh")
end

return PVEHitBallEndView
