function [sys,x0,str,ts,simStateCompliance] = vasca_NL(t,x,u,flag,x0,A_r,h_u,A_u,g)
    switch flag

        case 0
            [sys,x0,str,ts,simStateCompliance]=mdlInitializeSizes(x0);

        
        case 1
            sys=mdlDerivatives(t,x,u,A_r,h_u,A_u,g);

       
        case 2
            sys=mdlUpdate(t,x,u);

        
        case 3
            sys=mdlOutputs(t,x,u);

        case 4
            sys=mdlGetTimeOfNextVarHit(t,x,u);

 
        case 9
            sys=mdlTerminate(t,x,u);
        otherwise
            DAStudio.error('Simulink:blocks:unhandledFlag', num2str(flag));
    end
end


%
%=============================================================================
% mdlInitializeSizes
% Return the sizes, initial conditions, and sample times for the S-function.
%=============================================================================
%
function [sys,x0,str,ts,simStateCompliance]=mdlInitializeSizes(x0)

%
% call simsizes for a sizes structure, fill it in and convert it to a
% sizes array.
%
% Note that in this example, the values are hard coded.  This is not a
% recommended practice as the characteristics of the block are typically
% defined by the S-function parameters.
%
sizes = simsizes;

sizes.NumContStates  = 1;
sizes.NumDiscStates  = 0;
sizes.NumOutputs     = 1;
sizes.NumInputs      = 1;
sizes.DirFeedthrough = 1;
sizes.NumSampleTimes = 1;

sys = simsizes(sizes);

%
% str is always an empty matrix
%
str = [];

%
% initialize the array of sample times
%
ts  = [0 0];

% Specify the block simStateCompliance. The allowed values are:
%    'UnknownSimState', < The default setting; warn and assume DefaultSimState
%    'DefaultSimState', < Same sim state as a built-in block
%    'HasNoSimState',   < No sim state
%    'DisallowSimState' < Error out when saving or restoring the model sim state
simStateCompliance = 'UnknownSimState';

end

%
%=============================================================================
% mdlDerivatives
% Return the derivatives for the continuous states.
%=============================================================================
%
function sys=mdlDerivatives(t,x,u,A_r,h_u,A_u,g)

q_u = (A_u*sqrt(2*max(g*(x-h_u), 0)));
sys=(1/A_r) * (u - q_u); % dx/dt

% Please notice that each time simulink calls the S-Function with the
% proper flag to execute this routine, then the state will be updated with
% a solution of this (dx/dt) differential equations.
% dx/dt cannot be a complex number, this means that sqrt(2*g*(x-h_u))
% cannot be complex, i.e., 2*g*(x-h_u) >= 0.
% This is important to address because when calling the trim function, in
% order to find an equilibrium (given some initial x), it will try also
% different value of x compared to the provided value.
% Hence it may try also value of x so that x-h_u is < 0.
% Another solution would have been write as first instruction of the
% function: x = max(x, h_u). If x = h_y thus the square root results in 0
% and this is consistent with the model we are using. Indeed x = h_u is the
% surface level on which the water flows out.


end

%
%=============================================================================
% mdlUpdate
% Handle discrete state updates, sample time hits, and major time step
% requirements.
%=============================================================================
%
function sys=mdlUpdate(t,x,u)

sys = [];

end

%
%=============================================================================
% mdlOutputs
% Return the block outputs.
%=============================================================================
%
function sys=mdlOutputs(t,x,u)


sys = x; % y(t)

end

%
%=============================================================================
% mdlGetTimeOfNextVarHit
% Return the time of the next hit for this block.  Note that the result is
% absolute time.  Note that this function is only used when you specify a
% variable discrete-time sample time [-2 0] in the sample time array in
% mdlInitializeSizes.
%=============================================================================
%
function sys=mdlGetTimeOfNextVarHit(t,x,u)

sampleTime = 1;    %  Example, set the next hit to be one second later.
sys = t + sampleTime;

end

%
%=============================================================================
% mdlTerminate
% Perform any end of simulation tasks.
%=============================================================================
%
function sys=mdlTerminate(t,x,u)

sys = [];

end