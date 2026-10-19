# A physical contact calculation before a feeling

October 16, 2026, America/Regina. A limited, conditional mechanics connection, not implemented human touch. The whole autonomy rebuild remains unfinished and normal people runs remain blocked.

## What this adds

`normal_contact.py` computes compressive normal stress on the centre line below an explicitly specified circular contact. The supported mathematical case is a rigid, frictionless flat punch pressing on a homogeneous, isotropic, linearly elastic half-space in quasistatic equilibrium. It is not a full hand, layered skin or dynamic contact model.

`EmbodiedSession.carried_contact_audit` connects that calculation to this person's **actual exact carried material** and the world's explicitly supplied gravity. The radius, carried-force share, physical configuration, medium scope and applicability must be supplied separately. They are not guessed from inventory or chosen for the person. There is no default human geometry, receptor depth, support share, sensitivity or planet gravity.

The contact is a caller-specified conditional boundary for a backend calculation. It is not automatically formed, installed or maintained as a person's actual grasp/posture. Different queried configurations are different conditional calculations, not simultaneous contacts whose forces can be added freely. Forming contacts, distributing force across them and evolving posture still need physical processes.

The carried-force adapter partitions only the gravitational contribution for gravity-aligned normal loading. Its fraction is not a universal cap on human contact force. Active muscle force, inclined/frictional grip, prestress and other loads are not represented by that partition; separately justified normal loads can be evaluated by the standalone mechanics function. This case must not be used to forbid a stronger grip or pretend a hand's full force is known.

World gravity can now be explicitly initialized without installing a sensory receiver; later receivers must still agree with the existing shared gravity. A query never initializes gravity. Older unconnected checkpoints remain unconnected until explicit initialization.

Collecting more actual material can increase the calculated carried-force contribution. Swallowing moves matter into the retained-body account and reduces that carried contribution without losing whole body-plus-cargo mass. This is not the whole body's contact force: swallowed material and native body weight are not automatically assigned to the hand/contact.

The result stays on the backend. It creates no tactile percept, memory trace, object identity, pleasure, pain or action. It does not tell the person to put something down, use a tool, eat, stop working or follow a schedule. The existing carried-load sensory candidate is unchanged and is **not secretly replaced by this pressure calculation**.

## Source and mathematical boundary

[Saal and colleagues (2017)](https://doi.org/10.1073/pnas.1704856114) separates skin mechanics, peripheral spiking and population representation. Its fitting includes monkey afferents, with independent monkey/human comparisons; this does not establish a universal human receiver. Indexed primary methods and the authors' [Python mechanics function](https://github.com/hsaal/touchsim/blob/master/touchsim/transduction.py), `circ_load_vert_stress`, were inspected. The central-axis mathematical specialization was derived independently; no upstream code, fitted neural coefficients, fixed sampling rate or skin defaults were copied or installed. A complete upstream source/supplement/licence audit and replication were not performed. Direct PMC access returned a browser check. The author repository points to the Python implementation, but its package metadata fetch did not return usable content.

For total normal force `F`, radius `a` and depth `z`, the implemented specialization is:

`sigma_z = F * (a² + 3 z²) / (2 pi (a² + z²)²)`.

It follows from integrating the compressive point-force normal-stress kernel against the flat-punch circular traction boundary, then taking the on-axis case. Tests independently evaluate that traction integral by quadrature. Surface-centre and far-field limits, force linearity and SI length scaling provide additional checks. A radius is not contact area squared; the result is pressure in pascals, not a nerve firing rate or a felt intensity.

The [original Harding–Sneddon (1945) publisher page](https://doi.org/10.1017/S0305004100022325) supplied bibliographic/extract context only; the PDF route redirected to that extract. This is not a claim to have read its full derivation. The upstream function's historical reference likewise does not substitute for full original-paper access.

The [Johansson–Vallbo (1979) primary abstract](https://doi.org/10.1113/jphysiol.1979.sp012619) reports 334 recorded human units and regional differences among four classes. That is not 334 participants, a whole-body density or a lifetime sensory profile. No such parameter is transferred here. Contact-to-nerve and nerve-to-experience mechanisms remain separate work.

The implementation retains exact rational products of represented inputs until final conversion, with `math.pi` as the represented constant. A real nonzero result outside floating-point range raises an explicit numerical-model error rather than becoming clipped or zero pressure. This improves arithmetic, not the biological applicability of the model. Invalid geometry does not create a replacement contact or a minimum body size.

## Verification record

The final 114-source/four-data-file snapshot was frozen before focused/full checks. Only `embodied_actions.py` changes among existing source; `normal_contact.py` and its test file are added. The new file contains 29 test cases. The source contains 112 Python and two HTML files. Current XML, exact inventories/snapshot, console output, a fresh generated-world example and read-only checker are under `../out/autonomy-audit-2026-10-16/circular-contact/`.

**125 focused checks passed; the full working-copy suite passed 712 tests, one optional performance test skipped, two existing warnings, in 182.87 seconds.** The warnings remain the NumPy/skimage deprecation and terrain all-NaN slice. The named master/stable source baselines and four data files match. This is not an exhaustive stable-folder census.

The first frozen attempt is preserved separately: 123 checks passed and one failed because an infinite radius raised a raw `OverflowError` instead of the declared invalid-input `ValueError`. Both versions rejected the invalid condition; no normal signal or physical output was granted. Validation order was corrected and an additional tiny-negative-depth case was added. The preliminary 91-pass result preceded these final additions; do not treat it as testing the final source. Final counts and elapsed time are recorded in `verification.json` and `WORK-STATUS.md`.

The generated-world example preserves material/body mass and the existing private context, working and episodic state through a mid-drink checkpoint. Conditional contact forces follow actual cargo from 1 to 3/8 to 1/4 newton under the synthetic gravity/support case. Observer queries do not change the state or deliver the pressure as personal input. All checked body/material residuals are zero. The second individual receives no copied intake, observation or trace. The example's commands, initial state, contact geometry, medium declaration and kinetic/cognitive profiles remain synthetic.

The next dependency is applicable contact/posture dynamics and sensory reception together with the audited private attention/interpretation, affect and deliberation model. No publication or fixture here completes human touch or the whole experience–memory–choice milestone. Keep the full range in section 42 visible; this narrow mechanism must not become a replacement for it.
